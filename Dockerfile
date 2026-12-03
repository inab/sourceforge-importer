FROM python:3.10-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Application code (read-only at run time). See .dockerignore: no .env, no state.
WORKDIR /app
COPY requirements.txt .
RUN python3 -m pip install -r requirements.txt
COPY main.py utils.py request_utils.py ./

# Unprivileged user with a fixed uid so a bind-mounted host dir can be chowned to it.
RUN useradd --uid 1000 --create-home importer \
    && mkdir -p /data \
    && chown importer:importer /data

# The checkpoint, the HTML cache and the project count use relative paths, so
# running from /data puts them on the volume and --resume survives restarts.
VOLUME ["/data"]
WORKDIR /data
USER importer

# Database parameters are NOT in the image: pass them at run time with
#   docker run --env-file .env ...
ENTRYPOINT ["python3", "/app/main.py"]
CMD ["-l", "DEBUG"]
