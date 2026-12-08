from unittest import mock

from MooseDocs.tree import tokens

from virtual_test_bed.MooseDocs.extensions import vtbcommands


def _link(inline, **settings):
    command = vtbcommands.VtbObjectLinkCommand()
    root = tokens.Token(None)
    page = mock.Mock(name="page")
    info = {"inline": inline}
    command.createToken(root, info, page, {"text": settings.get("text")})
    return root


def test_command_name():
    assert vtbcommands.VtbObjectLinkCommand.COMMAND == "object_link"
    assert {"moose", "bison", "cardinal"} <= set(vtbcommands.OBJECT_URLS)


def test_link():
    link = _link("bison, materials/FeCrAlThermal").children[0]
    assert link["url"] == "https://mooseframework.inl.gov/bison/source/materials/FeCrAlThermal.html"
    assert link.children[0]["content"] == "FeCrAlThermal"


def test_link_text():
    assert _link("moose,kernels/HeatConduction", text="the kernel").children[0].children[0][
        "content"
    ] == "the kernel"


def test_unknown_code_and_missing_path():
    assert not _link("nosuchcode,kernels/HeatConduction").children
    assert not _link("moose").children
