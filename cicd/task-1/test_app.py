import unittest

from app import add, app


class TestAdd(unittest.TestCase):
    def test_add(self):
        self.assertEqual(add(2, 3), 5)


class TestRoutes(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()

    def test_health(self):
        res = self.client.get("/health")
        self.assertEqual(res.status_code, 200)
        self.assertEqual(res.get_json(), {"status": "ok"})

    def test_add_route(self):
        res = self.client.get("/add?a=2&b=3")
        self.assertEqual(res.get_json(), {"result": 5.0})

    def test_add_route_rejects_bad_input(self):
        res = self.client.get("/add?a=x&b=3")
        self.assertEqual(res.status_code, 400)
