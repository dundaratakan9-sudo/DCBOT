FROM denoland/deno:bin-2.9.10 AS deno
FROM python:3.12-slim-trixie
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 DATA_DIR=/data \
    DENO_DIR=/tmp/tini-deno DENO_NO_UPDATE_CHECK=1
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates ffmpeg libopus0 tini gosu \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 tinibot \
    && useradd -m --uid 10001 --gid 10001 tinibot \
    && mkdir -p /data && chown tinibot:tinibot /data
COPY --from=deno /deno /usr/local/bin/deno
WORKDIR /app
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt && pip check
COPY tini/ ./tini/
COPY tests/ ./tests/
COPY start.sh ./
RUN sed -i 's/\r$//' start.sh \
    && gosu tinibot python -c "from tini.__main__ import preflight; preflight()" \
    && gosu tinibot python -m unittest discover -v
ENTRYPOINT ["/usr/bin/tini","--","/bin/sh","/app/start.sh"]
CMD ["python","-m","tini"]
