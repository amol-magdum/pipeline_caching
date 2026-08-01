from fastapi import FastAPI

app = FastAPI(title="Platform Engineering Showcase")


@app.get("/health")
def health() -> dict:
    return {"status": "ok"}


@app.get("/")
def root() -> dict:
    return {"message": "Hello from the platform-engineering-showcase!"}
