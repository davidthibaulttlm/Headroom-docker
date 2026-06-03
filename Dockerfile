FROM ghcr.io/chopratejas/headroom:latest

# Install code extra with all dependencies
RUN pip install --no-cache-dir "headroom-ai[code]"

# Fix tokenizers version conflict AFTER (transformers needs <=0.23.0, got 0.23.1)
# This must come last to override whatever headroom-ai pulled in
RUN pip install --no-cache-dir --force-reinstall "tokenizers>=0.22.0,<=0.23.0"

# Entrypoint script — builds headroom proxy command from .env variables
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
