import urllib.error
from unittest import mock

from virtual_test_bed.MooseDocs.extensions import vtbcommands


def _http_error(code):
    return urllib.error.HTTPError("http://x", code, "msg", {}, None)


def test_command_name():
    assert vtbcommands.VtbObjectLinkCommand.COMMAND == "object_link"
    assert {"moose", "bison", "cardinal"} <= set(vtbcommands.OBJECT_URLS)


def test_url_exists():
    vtbcommands._URL_CACHE.clear()
    with mock.patch("urllib.request.urlopen") as urlopen:
        assert vtbcommands._url_exists("http://a")
        assert vtbcommands._url_exists("http://a")  # cached
        assert urlopen.call_count == 1


def test_url_missing():
    vtbcommands._URL_CACHE.clear()
    with mock.patch("urllib.request.urlopen", side_effect=_http_error(404)):
        assert vtbcommands._url_exists("http://b") is False


def test_url_unknown_when_offline():
    vtbcommands._URL_CACHE.clear()
    with mock.patch("urllib.request.urlopen", side_effect=urllib.error.URLError("offline")):
        assert vtbcommands._url_exists("http://c") is None
