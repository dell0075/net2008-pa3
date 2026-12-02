FROM python:3.12-slim
WORKDIR /app
RUN useradd -m pa3user
COPY logsum.py .
RUN mkdir /out && chown pa3user:pa3user /out
USER pa3user
ENTRYPOINT ["python", "logsum.py"]
