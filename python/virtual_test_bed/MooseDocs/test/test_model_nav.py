from unittest import mock

from MooseDocs.tree import tokens

from virtual_test_bed.MooseDocs.extensions import vtbcommands


def test_page_names():
    block = """
    a/first.md
    [Second page](a/second.md)
      [ with [brackets] ]( a/third.md )

    [](a/fourth.md)
"""
    assert vtbcommands._page_names(block) == [
        ("a/first.md", None),
        ("a/second.md", "Second page"),
        ("a/third.md", "with [brackets]"),
        ("a/fourth.md", None),
    ]


def test_contents_link_text():
    root = tokens.Token(None)
    page = mock.Mock(name="page")
    settings = "\n    a/first.md\n    [Custom](a/second.md)\n"
    vtbcommands.VtbModelNavCommand().createToken(root, {}, page, settings)
    items = root.children[1].children
    first, second = (item.children[0] for item in items)
    assert first["page"] == "a/first.md" and not first.children
    assert second["page"] == "a/second.md" and second.children[0]["content"] == "Custom"
