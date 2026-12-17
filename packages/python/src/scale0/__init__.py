class Scale0:
    def __init__(self, api_key: str, base_url: str = "https://api.scale0.sh") -> None:
        self.api_key = api_key
        self.base_url = base_url.rstrip("/")
