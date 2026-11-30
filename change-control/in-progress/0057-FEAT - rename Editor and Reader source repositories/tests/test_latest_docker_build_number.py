import io
import importlib.util
import json
import pathlib
import unittest

SCRIPT = pathlib.Path(__file__).resolve().parents[0] / 'latest-docker-build-number.py'

class Response(io.BytesIO):
    def __enter__(self): return self
    def __exit__(self, *args): self.close()

class Tests(unittest.TestCase):
    def test_pagination_and_numeric_max(self):
        pages = [
            {'results': [{'name': '0.0.9-build-9'}, {'name': 'latest'}], 'next': 'https://hub.docker.com/v2/repositories/rsmaxwell/diaries-editor/tags?page=2'},
            {'results': [{'name': '0.0.9-build-86'}, {'name': '0.0.9-build-10'}], 'next': None},
        ]
        def open_page(request, timeout): return Response(json.dumps(pages.pop(0)).encode())
        self.assertEqual(module.latest_build('rsmaxwell/diaries-editor', open_page), 86)
    def test_missing_tags_fails(self):
        def open_page(request, timeout): return Response(b'{"results":[{"name":"latest"}],"next":null}')
        with self.assertRaises(ValueError): module.latest_build('rsmaxwell/diaries-reader', open_page)

spec = importlib.util.spec_from_file_location('docker_resolver', SCRIPT)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
if __name__ == '__main__': unittest.main()
