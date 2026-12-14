#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.14"
# dependencies = [
#     "gitpython>=3.1.46",
#     "pygithub>=2.9.0",
#     "python-gitlab>=6.5.0",
#     "pyyaml>=6.0.3",
# ]
# ///

"""
Run this script with uv (https://docs.astral.sh/uv/), which reads the dependency
block at the top of this file and installs them (and Python >= 3.14 if needed) in a cached environment.
Plain `python` will fail with missing modules unless the dependencies are installed.

To use this script to update the VTBs submodules, from the scripts directory,
run the following command:
uv run submodule_updater.py ..

Examples:
  # Update every submodule to origin/master, push, and open a PR
  uv run submodule_updater.py ..

  # Update every submodule to the latest HPC module versions (run on HPC)
  uv run submodule_updater.py .. --use-hpc-submodules

  # Update only bison (to its HPC version), commit locally, do not push
  uv run submodule_updater.py .. --use-hpc-submodules --only bison --no-push

  # Update only griffin to a specific commit
  uv run submodule_updater.py .. --only griffin griffin:abc1234

  # Push the branch but do not open a PR
  uv run submodule_updater.py .. --no-pr
"""

import os
import atexit
import argparse
import yaml
import re
import textwrap
import subprocess
import sys
import shlex
import shutil
import tempfile

import git
import github # provided by the 'pygithub' package (installed by uv from the dependency block)

def parse_args():
    parser = argparse.ArgumentParser(prog = 'appupdate', description = 'Update submodules in an application',
                                     epilog = __doc__, formatter_class=argparse.RawTextHelpFormatter)

    parser.add_argument('--no-push', action='store_true',
                        help='Commit locally only: do not push and do not open a PR/MR.\n'
                             'No config file / API token is required.')
    parser.add_argument('--no-pr', action='store_true',
                        help='Push the head branch but do not open a PR/MR.\n'
                             'No config file / API token is required.')
    parser.add_argument('--only', action='append', default=[], metavar='SUBMODULE',
                        help='Only update this submodule (e.g. "bison" or "apps/bison").\n'
                             'May be repeated or comma-separated. All other submodules are left\n'
                             'at the commit recorded in the base branch.')
    parser.add_argument('--skip-submodules', action='append', default=[], metavar='SUBMODULE',
                        help='Submodule to skip (e.g. "moose" or "apps/moose").\n'
                             'May be repeated or comma-separated.')
    parser.add_argument('--force', '-f', action='store_true',
                        help='Force push, and rebuild the head branch even if it has commits not made\n'
                             'by this script (those commits are dropped from the branch)')

    parser.add_argument('--head-branch', default='submodule_update', help='The head branch, default: \'submodule_update\'')
    parser.add_argument('--head-remote', default='origin', help='The head remote, default: \'origin\'')
    parser.add_argument('--base-branch', default='devel', help='The base branch, default: \'devel\'')
    parser.add_argument('--base-remote', default='upstream', help='The base remote, default: \'upstream\'')
    parser.add_argument('--default-ref', default='origin/master',
                        help='Ref to update submodules to when no explicit SHA is given and\n'
                             '--use-hpc-submodules is not set, default: \'origin/master\'')

    parser.add_argument('repo', help='Path to the repository')
    parser.add_argument('--use-hpc-submodules', action='store_true',
                        help='Update submodules to the latest HPC module versions. This should be run on HPC only.\n'
                             'Submodules without a discoverable HPC version are NOT updated.')
    parser.add_argument('submodule_sha1', nargs='*', metavar='SUBMODULE:SHA1',
                        help='Submodule name and the version to update it to (e.g. bison:abc1234).\n'
                             'Takes precedence over --use-hpc-submodules. If --only is given, these\n'
                             'submodules are added to the --only list.\n'
                             'Submodules are only ever moved forward: the target must contain the current\n'
                             'commit in its history, whether it comes from here, from HPC, or from\n'
                             '--default-ref. Older or diverged targets (e.g. moose `next`) are skipped\n'
                             'and must be updated manually.')

    parser.add_argument('--config-file', default="./config.yaml",
                        help=textwrap.dedent("""\
                        Path to yaml file containing the personal access token to the repository being updated.
                        Only needed when opening a PR. Relative paths are resolved against the current
                        directory first, then the scripts directory.
                        The file should have the following format:
                        tokens:
                          <host>: your_personal_access_token_here
                        """))

    # Intermixed parsing allows positionals (repo, SUBMODULE:SHA1) to appear between options
    return parser.parse_intermixed_args()

def split_list(values):
    """Flatten repeated and/or comma-separated option values."""
    out = []
    for value in values:
        out.extend(v.strip() for v in value.split(',') if v.strip())
    return out

def resolve_submodule(name, submodules):
    """Map a user-supplied name ('bison', 'apps/bison', 'SAM', 'ci/msd-tc') to a submodule."""
    key = name.strip().rstrip('/').lower()
    for sm in submodules:
        path = sm.path.lower()
        candidates = {sm.name.lower(), path, os.path.basename(path),
                      path[len('apps/'):] if path.startswith('apps/') else path}
        if key in candidates:
            return sm
    valid = ', '.join(os.path.basename(sm.path) for sm in submodules)
    raise SystemExit(f'Unknown or uninitialized submodule \'{name}\'. Valid submodules: {valid}')

def parse_remote(repo, remote):
    if not hasattr(repo.remotes, remote):
        raise SystemExit(f'Repo {repo.working_dir} is missing remote \'{remote}\'')

    url = getattr(repo.remotes, remote).url
    pattern = r'^(git@|https://)([0-9a-zA-Z_.-]+)(:|/)([0-9a-zA-Z_.-]+)/([0-9a-zA-Z_-]+)(?:\.git)?'
    match_remote = re.match(pattern, url)
    if not match_remote:
        raise SystemExit(f'Failed to parse repo from {url}')
    return match_remote.group(2), match_remote.group(4), match_remote.group(5)

def connect_api(host, namespace, repo_name, config_tokens):
    if host not in config_tokens:
        raise SystemExit(f'API token for {host} not found')

    if 'github' in host:
        github_kwargs = {'auth': github.Auth.Token(config_tokens[host])}
        if host != 'github.com':
            github_kwargs['base_url'] = 'https://' + host + '/api/v3'
        gh = github.Github(**github_kwargs)
        return gh.get_repo(f'{namespace}/{repo_name}')

    raise SystemExit(f'Host \'{host}\' not supported.')

def load_config(config_file):
    candidates = [config_file]
    if not os.path.isabs(config_file):
        candidates.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), config_file))
    for path in candidates:
        if os.path.isfile(path):
            with open(path, 'r') as f:
                return yaml.safe_load(f)
    raise SystemExit(f'Config file \'{config_file}\' not found (needed to open a PR; '
                     'use --no-pr or --no-push to skip PR creation)')

def run_module_cmd(module_args):
    """Run an Lmod `module` command in a bash login shell so the `module` function is defined.
    Returns (returncode, combined stdout+stderr)."""
    cmd = 'module ' + ' '.join(shlex.quote(a) for a in module_args)
    result = subprocess.run(['bash', '-lc', cmd], stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            text=True, timeout=300)
    return result.returncode, result.stdout

HPC_MODULE_PATTERN = re.compile(r'^\s*([0-9A-Za-z_.+-]+-openmpi)/(\d{4}\.\d{2}\.\d{2})-([0-9a-f]{7,40})\s*$',
                                re.MULTILINE)

def load_hpc_modules():
    """List every available module once with `module -t spider` and collect the
    <app>-openmpi/YYYY.MM.DD-<sha> versions. Returns {module_name: [(date, sha), ...]}.
    One terse spider call is much faster than a `module spider <name>` per submodule."""
    try:
        code, out = run_module_cmd(['-t', 'spider'])
    except subprocess.TimeoutExpired:
        raise SystemExit('--use-hpc-submodules: `module -t spider` timed out')
    except OSError as e:
        raise SystemExit(f'--use-hpc-submodules: failed to run `module`: {e}')
    if code != 0:
        raise SystemExit('--use-hpc-submodules: the `module` command is not available '
                         f'(is this an HPC login node with Lmod?). Output:\n{out.strip()}')
    modules = {}
    for name, date, sha in HPC_MODULE_PATTERN.findall(out):
        modules.setdefault(name.lower(), []).append((date, sha))
    if not modules:
        raise SystemExit('--use-hpc-submodules: `module -t spider` listed no '
                         '<app>-openmpi/YYYY.MM.DD-<sha> modules')
    # Every listed module version, to suggest names when an app has no matching build
    all_versions = sorted({line.strip() for line in out.splitlines()
                           if '/' in line and not line.strip().endswith('/')})
    return modules, all_versions

def normalize_app_name(name):
    """Compare app names ignoring case, '-' and '_' (blue_crab ~ bluecrab, relap-7 ~ relap7, SAM ~ sam)."""
    return re.sub(r'[^0-9a-z]', '', name.lower())

def find_hpc_sha(submodule, hpc_modules, all_versions):
    """Return (sha, module_version) for the newest <app>-openmpi/YYYY.MM.DD-<sha> module, or (None, reason)."""
    app = normalize_app_name(os.path.basename(submodule.path))
    for module, versions in hpc_modules.items():
        if normalize_app_name(module[:-len('-openmpi')]) == app:
            # YYYY.MM.DD sorts lexicographically, so max() is the newest
            date, sha = max(versions)
            return sha, f'{module}/{date}-{sha}'
    similar = [v for v in all_versions if normalize_app_name(v.split('/')[0]).startswith(app)]
    hint = f'; similar modules found: {", ".join(similar[-5:])}' if similar else ''
    return None, f'no <app>-openmpi/YYYY.MM.DD-<sha> module matching \'{app}\'{hint}'

def is_ancestor(repo, a, b):
    """True if commit a is an ancestor of (or equal to) commit b."""
    status = repo.git.merge_base('--is-ancestor', a, b,
                                 with_extended_output=True, with_exceptions=False)[0]
    if status not in (0, 1):
        raise git.exc.GitCommandError(['git', 'merge-base', '--is-ancestor', a, b], status)
    return status == 0

def same_content_parents(commit):
    """Parents of a merge commit that have exactly the same file contents as the merge.
    NCRC app `master` branches (and HPC builds) are merge commits whose contents equal the
    `devel` commit they brought in, but the merge itself never appears in `devel`'s history."""
    if len(commit.parents) < 2:
        return []
    return [p for p in commit.parents if p.tree.hexsha == commit.tree.hexsha]

def compare_commits(repo, current, target):
    """Decide whether moving a submodule from `current` to `target` is forward, backward, a no-op,
    or between diverged branches. Only commit history and contents are used, never dates.
    Returns (direction, via) where via is the equivalent commit used for the decision, if any."""
    if current.tree.hexsha == target.tree.hexsha:
        return 'same', None
    if is_ancestor(repo, current.hexsha, target.hexsha):
        return 'forward', None
    if is_ancestor(repo, target.hexsha, current.hexsha):
        return 'backward', None
    # A release merge on `master` is equivalent to the `devel` commit it brought in
    for equivalent in same_content_parents(target):
        if is_ancestor(repo, equivalent.hexsha, current.hexsha):
            return 'backward', equivalent
    for equivalent in same_content_parents(current):
        if is_ancestor(repo, equivalent.hexsha, target.hexsha):
            return 'forward', equivalent
    return 'diverged', None

def add_git_config_env(key, value):
    """Apply a git config override to every git command this process runs (git >= 2.31)."""
    count = int(os.environ.get('GIT_CONFIG_COUNT', '0'))
    os.environ[f'GIT_CONFIG_KEY_{count}'] = key
    os.environ[f'GIT_CONFIG_VALUE_{count}'] = value
    os.environ['GIT_CONFIG_COUNT'] = str(count + 1)

def ensure_git_lfs(git_repo):
    """The superproject stores files in Git LFS, so checkout/reset need git-lfs when the LFS
    filter is configured. If git-lfs is not on PATH, try `module load git-lfs` for this process
    only; failing that, disable the LFS filter for this process so LFS files are left as pointers."""
    try:
        lfs_filter = git_repo.git.config('--get', 'filter.lfs.process')
    except git.exc.GitCommandError:
        lfs_filter = ''
    if not lfs_filter or shutil.which('git-lfs'):
        return

    try:
        result = subprocess.run(['bash', '-lc', 'module load git-lfs >/dev/null 2>&1 && command -v git-lfs'],
                                stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, timeout=120)
        lfs_path = result.stdout.strip().splitlines()[-1] if result.returncode == 0 and result.stdout.strip() else ''
    except (OSError, subprocess.TimeoutExpired):
        lfs_path = ''

    if lfs_path and os.path.isfile(lfs_path):
        os.environ['PATH'] = os.path.dirname(lfs_path) + os.pathsep + os.environ.get('PATH', '')
        print(f'git-lfs not on PATH; using {lfs_path} from `module load git-lfs` (this script only)')
        return

    print('WARNING: git-lfs not found (on PATH or via `module load git-lfs`). LFS files in the\n'
          '         superproject will be checked out as pointer files; run `git lfs pull` later\n'
          '         with git-lfs available if you need their contents.')
    for key in ('process', 'smudge', 'clean'):
        add_git_config_env(f'filter.lfs.{key}', '')
    add_git_config_env('filter.lfs.required', 'false')
    # `git lfs install` also adds post-checkout/post-commit/post-merge/pre-push hooks that call
    # git-lfs and fail without it. Point this process's git commands at an empty hooks directory.
    add_git_config_env('core.hooksPath', tempfile.mkdtemp(prefix='submodule_updater_hooks_'))

def check_clean_worktree(git_repo, submodule_paths):
    """Refuse to run if the superproject has uncommitted changes to tracked files: switching to
    the update branch must never touch someone's work. A submodule checked out at a different
    commit (unstaged pointer change) is allowed, since submodule checkouts are restored at exit."""
    out = git_repo.git.status('--porcelain', '--untracked-files=no', '--ignore-submodules=dirty')
    blocking = []
    for line in out.splitlines():
        if not line.strip():
            continue
        staged, unstaged, path = line[0], line[1], line[3:]
        if staged != ' ' or (unstaged != ' ' and path not in submodule_paths):
            blocking.append(line)
    if blocking:
        listing = '\n'.join(f'    {line}' for line in blocking[:20])
        more = f'\n    ... and {len(blocking) - 20} more' if len(blocking) > 20 else ''
        raise SystemExit(f'{git_repo.working_dir} has uncommitted changes:\n{listing}{more}\n'
                         'Commit or stash them (git stash) before running this script.')

def check_untracked_collisions(git_repo, target_ref):
    """Refuse to switch to target_ref if it tracks a path that currently exists here as an untracked
    or ignored file: git refuses for untracked files but silently overwrites ignored ones."""
    target_paths = set(git_repo.git.ls_tree('-r', '--name-only', target_ref).splitlines())
    head_paths = set(git_repo.git.ls_tree('-r', '--name-only', 'HEAD').splitlines())
    collisions = sorted(p for p in target_paths - head_paths
                        if os.path.lexists(os.path.join(git_repo.working_dir, p)))
    if collisions:
        listing = '\n'.join(f'    {p}' for p in collisions[:20])
        more = f'\n    ... and {len(collisions) - 20} more' if len(collisions) > 20 else ''
        raise SystemExit(f'These untracked/ignored files would be overwritten by {target_ref}:\n'
                         f'{listing}{more}\nMove or delete them before running this script.')

def check_dirty_submodules(repo_path, submodules):
    """Refuse to run if a submodule has uncommitted changes to its own tracked files, since this
    script checks out other commits in it. Nested submodule pointer changes (e.g. bison's moose)
    are ignored: they are normal and are not touched."""
    dirty = []
    for sm in submodules:
        out = git.cmd.Git(os.path.join(repo_path, sm.path)).status(
            '--porcelain', '--untracked-files=no', '--ignore-submodules=all')
        if out.strip():
            dirty.append(f'    {sm.path}: ' + ', '.join(l[3:] for l in out.splitlines()[:5])
                         + (' ...' if len(out.splitlines()) > 5 else ''))
    if dirty:
        raise SystemExit('These submodules have uncommitted changes:\n' + '\n'.join(dirty) +
                         '\nCommit or stash them inside the submodule, or exclude it with '
                         '--skip-submodules, before running this script.')

def check_head_branch_commits(git_repo, head_branch, base_ref, force):
    """The head branch is rebuilt from base_ref on every run. Refuse if it holds commits that this
    script did not make (someone's own work), unless --force is given."""
    if head_branch not in [b.name for b in git_repo.branches]:
        return
    # Subjects used by this script, past and present ('Update submodules. Refs #0.' is the old one)
    script_subject = re.compile(r'^Update submodules\.?( Refs #\d+\.?)?$')
    foreign = [line for line in git_repo.git.log('--format=%h %s', f'{base_ref}..{head_branch}').splitlines()
               if not script_subject.match(line.split(' ', 1)[-1])]
    if foreign and not force:
        listing = '\n'.join(f'    {line}' for line in foreign[:20])
        raise SystemExit(f"Branch '{head_branch}' has commits that are not on {base_ref} and were not made "
                         f'by this script:\n{listing}\nThis script rebuilds that branch from {base_ref}, which '
                         'would drop them. Use a different --head-branch, move those commits, or pass --force.')

def record_checkout_state(repo):
    """Return (branch name or None if detached, commit sha) for a repo's HEAD."""
    try:
        branch = repo.active_branch.name
    except TypeError:
        branch = None
    return branch, repo.head.commit.hexsha

def restore_checkout_state(repo_path, orig_state, submodule_states, head_branch):
    """Switch the superproject back to the branch (or detached commit) it started on and put each
    submodule back where it was. Runs at exit, including after errors and Ctrl-C."""
    orig_branch, orig_sha = orig_state
    orig_ref = orig_branch or orig_sha
    orig_text = f"'{orig_branch}'" if orig_branch else f'detached HEAD at {orig_sha[:7]}'
    superproject = git.cmd.Git(repo_path)
    try:
        # Unstage anything staged but not committed (only possible after an error). This only
        # touches the index; the working tree was verified clean before the script changed it.
        superproject.reset('-q')
        superproject.checkout('-q', orig_ref)
    except git.exc.GitCommandError as e:
        print(f"\nWARNING: could not switch back to {orig_text}: {(e.stderr or '').strip()}\n"
              f"         You are still on '{head_branch}'. Switch back manually with: git checkout {orig_ref}")
        return
    failed = []
    for path, (branch, sha) in submodule_states.items():
        try:
            git.cmd.Git(os.path.join(repo_path, path)).checkout('-q', branch or sha)
        except git.exc.GitCommandError:
            failed.append(f'{path} (was {branch or sha[:7]})')
    print(f'\nSwitched back to {orig_text} and restored submodule checkouts.')
    if failed:
        print('WARNING: could not restore these submodules: ' + ', '.join(failed))
    if superproject.log('-1', '--format=%s', head_branch).startswith('Update submodules'):
        print(f"The submodule updates are on local branch '{head_branch}' (git show --stat {head_branch}).")

def mask_config_file_arg(argv):
    masked = []
    skip_next = False
    for arg in argv:
        if skip_next:
            masked.append(os.path.join('<redacted>', os.path.basename(arg)))
            skip_next = False
            continue
        if arg == '--config-file':
            masked.append(arg)
            skip_next = True
            continue
        if arg.startswith('--config-file='):
            config_path = arg.split('=', 1)[1]
            masked_path = os.path.join('<redacted>', os.path.basename(config_path))
            masked.append(f'--config-file={masked_path}')
            continue
        masked.append(arg)
    return masked

def quote_arg(arg):
    if arg.startswith('<redacted>/') or arg.startswith('--config-file=<redacted>/'):
        return arg
    return shlex.quote(arg)

if __name__ == "__main__":
    # Parse arguments
    args = parse_args()
    head_remote = args.head_remote
    head_branch = args.head_branch
    base_remote = args.base_remote
    base_branch = args.base_branch
    do_push = not args.no_push
    do_pr = do_push and not args.no_pr

    # Load the git repo
    repo_path = os.path.realpath(args.repo)
    try:
        git_repo = git.Repo(repo_path)
    except Exception:
        raise SystemExit(repo_path + ' is not a valid git repository')

    # Validate the remotes. The base remote is always needed (we reset to it);
    # its host/namespace and the head remote are only needed if we push.
    if not hasattr(git_repo.remotes, base_remote):
        raise SystemExit(f'Repo {git_repo.working_dir} is missing remote \'{base_remote}\'')
    if do_push:
        base_host, base_namespace, base_repo = parse_remote(git_repo, base_remote)
        head_host, head_namespace, head_repo = parse_remote(git_repo, head_remote)
        if head_host != base_host:
            raise SystemExit(f'Host mismatch between remotes \'{head_remote}\' and \'{base_remote}\'')

    # The config file / API token is only needed to open a PR. Connect up front so
    # credential problems fail before any destructive git operations.
    base_repo_api = None
    if do_pr:
        config = load_config(args.config_file)
        base_repo_api = connect_api(base_host, base_namespace, base_repo, config['tokens'])

    # Get list of active modules
    submodules = [sm for sm in git_repo.submodules if sm.module_exists()]

    # Resolve user-provided names up front so typos fail before any git operations
    user_sha1 = {}
    for ss1 in args.submodule_sha1:
        if ':' not in ss1:
            raise SystemExit(f'Invalid SUBMODULE:SHA1 argument \'{ss1}\'')
        sm_name, sha1 = ss1.rsplit(':', 1)
        if not sha1:
            raise SystemExit(f'Missing SHA1 in argument \'{ss1}\'')
        user_sha1[resolve_submodule(sm_name, submodules).name] = sha1

    skip_names = {resolve_submodule(n, submodules).name for n in split_list(args.skip_submodules)}
    only_names = {resolve_submodule(n, submodules).name for n in split_list(args.only)}
    if only_names:
        only_names |= set(user_sha1)

    targets = [sm for sm in submodules
               if sm.name not in skip_names and (not only_names or sm.name in only_names)]
    if not targets:
        raise SystemExit('No submodules selected for update')

    # Never touch the user's work: require a clean tree and remember where everything is so it can
    # be restored at exit. Done before any slow lookups so problems are reported immediately.
    check_clean_worktree(git_repo, {sm.path for sm in submodules})
    check_dirty_submodules(repo_path, [sm for sm in submodules if sm.name not in skip_names])
    orig_state = record_checkout_state(git_repo)
    submodule_states = {sm.path: record_checkout_state(git.Repo(os.path.join(repo_path, sm.path)))
                        for sm in submodules}

    masked_argv = mask_config_file_arg(sys.argv[1:])
    pr_command = "uv run " + " ".join(quote_arg(a) for a in [sys.argv[0]] + masked_argv)
    pr_header = ("This PR was generated by running the following command from the repository root:\n"
                 f"{pr_command}\n")
    print(pr_header)
    pr_body_text = pr_header + "\nUpdates application submodules:\n"

    def log(info):
        global pr_body_text
        print(info)
        pr_body_text += f"{info}\n"

    # Per-submodule outcome, printed as a summary at the end and added to the PR description
    SUMMARY_ORDER = ['Updated', 'Already up to date', 'Skipped: target is older than current',
                     'Skipped: diverged branches (update manually)', 'Skipped: no HPC version',
                     'Skipped: error', 'Skipped by request']
    summary = {key: [] for key in SUMMARY_ORDER}

    # Load the hpc submodules if requested
    hpc_sha1 = {}
    hpc_detail = {}
    if args.use_hpc_submodules:
        print('Listing HPC modules (module -t spider)...')
        hpc_modules, hpc_all_versions = load_hpc_modules()
        log('Looking for hpc submodule versions')
        for submodule in targets:
            if submodule.name in user_sha1:
                continue
            sha1, detail = find_hpc_sha(submodule, hpc_modules, hpc_all_versions)
            if sha1:
                hpc_sha1[submodule.name] = sha1
                hpc_detail[submodule.name] = detail
                log(f"  - Found hpc module {detail} for submodule {submodule.name}")
            else:
                log(f"  - Could not determine hpc version for {submodule.name}: {detail}")

    ensure_git_lfs(git_repo)

    base_ref = f'{base_remote}/{base_branch}'
    print(f'Fetching {base_remote}')
    git_repo.git.fetch(base_remote)
    check_untracked_collisions(git_repo, base_ref)
    check_head_branch_commits(git_repo, head_branch, base_ref, args.force)

    has_head_branch = head_branch in [branch.name for branch in git_repo.branches]
    if has_head_branch:
        previous = git_repo.commit(head_branch).hexsha
        print(f"Rebuilding branch '{head_branch}' from {base_ref} "
              f'(previously at {previous[:7]}; recover with `git branch <name> {previous[:7]}`)')
    else:
        print(f"Creating branch '{head_branch}' from {base_ref}")
    # `checkout -B` (unlike `reset --hard`) refuses to overwrite untracked files
    try:
        git_repo.git.checkout('-B', head_branch, base_ref)
    except git.exc.GitCommandError as e:
        raise SystemExit(f"Could not switch to '{head_branch}': {(e.stderr or '').strip()}")
    if orig_state[0] != head_branch:
        atexit.register(restore_checkout_state, repo_path, orig_state, submodule_states, head_branch)

    print('Syncing submodules to superproject commits')
    for submodule in submodules:
        if submodule.name in skip_names:
            log(f'  - {submodule} SKIPPED (sync)')
            continue
        try:
            git_repo.git.submodule('update', '--', submodule.path)
        except git.exc.GitCommandError as e:
            err_text = (e.stderr or '').strip()
            log(f'  - WARNING: {submodule} sync failed; skipping ({err_text})')

    log('\nUpdating submodules')
    for submodule in submodules:
        if submodule.name in skip_names:
            log(f'  - {submodule} SKIPPED')
            summary['Skipped by request'].append(submodule.path)
            continue
        if only_names and submodule.name not in only_names:
            continue

        if submodule.name in user_sha1:
            sha1, source = user_sha1[submodule.name], 'requested'
            source_detail = f'requested {sha1}'
        elif submodule.name in hpc_sha1:
            sha1, source = hpc_sha1[submodule.name], 'HPC'
            source_detail = hpc_detail[submodule.name]
        elif args.use_hpc_submodules:
            log(f'  - WARNING: {submodule} has no HPC version; not updating')
            summary['Skipped: no HPC version'].append(submodule.path)
            continue
        else:
            sha1, source = args.default_ref, args.default_ref
            source_detail = args.default_ref

        sm_git_repo = git.Repo(os.path.join(repo_path, submodule.path))
        try:
            sm_git_repo.git.fetch('origin')
        except git.exc.GitCommandError as e:
            err_text = (e.stderr or '').strip()
            info = f'  - WARNING: {submodule} fetch failed; skipping update'
            if err_text:
                info += f' ({err_text})'
            log(info)
            summary['Skipped: error'].append(f'{submodule.path} (fetch failed)')
            continue

        current = sm_git_repo.head.commit
        current_sha = current.hexsha[:7]
        try:
            target = sm_git_repo.commit(sha1)
        except (git.exc.GitCommandError, ValueError, git.exc.BadName):
            log(f'  - WARNING: {submodule} could not resolve \'{sha1}\'; skipping update')
            summary['Skipped: error'].append(f'{submodule.path} (could not resolve {sha1})')
            continue

        if target.hexsha == current.hexsha:
            log(f'  - {submodule} already at {current_sha} ({sha1})')
            summary['Already up to date'].append(f'{submodule.path} ({current_sha})')
            continue

        # Only ever move a submodule forward, whatever the source of the target (explicit SHA, HPC
        # build, or default ref): users of the base branch must not get an older app. Commit dates
        # are not used: they are unreliable for old branches that were merged or fast-forwarded late.
        try:
            direction, via = compare_commits(sm_git_repo, current, target)
        except git.exc.GitCommandError:
            log(f'  - WARNING: {submodule} could not compare current ({current_sha}) with {source} '
                f'({target.hexsha[:7]}); skipping update')
            summary['Skipped: error'].append(f'{submodule.path} (could not compare commits)')
            continue

        via_text = f', same contents as {via.hexsha[:7]}' if via is not None else ''
        if direction == 'same':
            log(f'  - {submodule} current ({current_sha}) has the same contents as {source} '
                f'({target.hexsha[:7]}); nothing to update')
            summary['Already up to date'].append(f'{submodule.path} ({current_sha})')
            continue
        if direction == 'backward':
            log(f'  - {submodule} not updated: current ({current_sha}) is newer than {source} '
                f'({target.hexsha[:7]}{via_text}); updating would be a regression')
            summary['Skipped: target is older than current'].append(
                f'{submodule.path} (current {current_sha}, {source} {target.hexsha[:7]})')
            continue
        if direction == 'diverged':
            log(f'  - WARNING: {submodule} current ({current_sha}) and {source} ({target.hexsha[:7]}) '
                'are on diverged branches; skipping update to avoid a regression. '
                'Update this submodule manually if intended.')
            summary['Skipped: diverged branches (update manually)'].append(
                f'{submodule.path} (current {current_sha}, {source} {target.hexsha[:7]})')
            continue

        log(f'  - UPDATED {submodule}: {current_sha} -> {target.hexsha[:7]} ({source_detail})')
        summary['Updated'].append(f'{submodule.path}: {current_sha} -> {target.hexsha[:7]} ({source_detail})')
        sm_git_repo.git.checkout(target.hexsha)
        git_repo.git.add(submodule.path)

    log('\nSummary')
    for key in SUMMARY_ORDER:
        entries = summary[key]
        if key != 'Updated' and not entries:
            continue
        log(f'  {key} ({len(entries)}):')
        for entry in entries or ['none']:
            log(f'    - {entry}')

    # If there is a diff between HEAD and the index
    # i.e., if there is something to commit
    if len(git_repo.index.diff(git_repo.head.commit)) == 0:
        print('\nNo submodule changes to commit; nothing to push')
        git_repo.close()
        sys.exit(0)

    git_repo.git.commit('-m', 'Update submodules\n\nRefs #0')
    print(f'\nCommitted submodule updates to local branch \'{head_branch}\'')

    if not do_push:
        print('--no-push given: not pushing and not opening a PR')
    else:
        print(f'Pushing \'{head_branch}\' to {head_host}:{head_namespace}/{head_repo}')

        # In the case that the head branch already existed, we need to force push
        # because we have reset local to base_remote/base_branch.
        extra_args = []
        if args.force or has_head_branch:
            extra_args.append('-f')

        git_repo.git.push(*extra_args, head_remote, head_branch)

        if not do_pr:
            print('--no-pr given: not opening a PR')
        else:
            print(f'Creating PR at {base_host}/{base_namespace}/{base_repo}')
            existing = list(base_repo_api.get_pulls(state='open', base=base_branch,
                                                    head=f'{head_namespace}:{head_branch}'))
            if existing:
                print(f'PR already exists at {existing[0].html_url}')
            else:
                pr = base_repo_api.create_pull(title='Submodule update',
                                               body=pr_body_text,
                                               head=f'{head_namespace}:{head_branch}',
                                               base=base_branch)
                print(f'Created pull request {pr.html_url}')

    git_repo.close()
