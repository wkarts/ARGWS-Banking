FROM python:3.12-slim
LABEL org.opencontainers.image.source="https://github.com/wkarts/ARGWS-Banking"
LABEL org.opencontainers.image.description="ARGWS Banking - exemplo Python independente"
LABEL org.opencontainers.image.licenses="Proprietary"
WORKDIR /app
COPY python/ ./python/
RUN pip install --no-cache-dir ./python
COPY examples/demo.py .
USER 65534
CMD ["python","demo.py"]
