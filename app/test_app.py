from app import app


def test_index():
    res = app.test_client().get("/")
    assert res.status_code == 200
    assert res.get_json()["message"] == "Hello from Flask"


def test_healthz():
    res = app.test_client().get("/healthz")
    assert res.status_code == 200
    assert res.get_json() == {"status": "ok"}


def test_version():
    res = app.test_client().get("/version")
    assert res.status_code == 200
    assert "version" in res.get_json()


def test_unknown_route_returns_404():
    res = app.test_client().get("/nimporte-quoi")
    assert res.status_code == 404
