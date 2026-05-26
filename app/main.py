"""
main.py — starter entry point for an AI project

This is just a working skeleton to prove the container runs.
Replace it with your actual project code.
"""

import os
import redis
from dotenv import load_dotenv

# Load variables from .env into os.environ
load_dotenv()


def check_redis_connection():
    """Try connecting to Redis and return status."""
    redis_url = os.getenv("REDIS_URL", "redis://redis:6379")
    try:
        client = redis.from_url(redis_url, socket_connect_timeout=2)
        client.ping()
        return True, "Redis connected successfully"
    except Exception as e:
        return False, f"Redis connection failed: {e}"


def main():
    print("=" * 50)
    print("  AI Project Container — Running")
    print("=" * 50)

    # Print key environment variables (never print actual API keys!)
    app_env = os.getenv("APP_ENV", "not set")
    has_anthropic = bool(os.getenv("ANTHROPIC_API_KEY"))
    has_openai = bool(os.getenv("OPENAI_API_KEY"))

    print(f"  App environment : {app_env}")
    print(f"  Anthropic key   : {'set' if has_anthropic else 'NOT SET'}")
    print(f"  OpenAI key      : {'set' if has_openai else 'NOT SET'}")

    # Check Redis
    ok, message = check_redis_connection()
    print(f"  Redis status    : {message}")

    print("=" * 50)
    print("  Container is healthy. Add your project code here.")
    print("=" * 50)


if __name__ == "__main__":
    main()
