FROM python:3.12-slim
RUN useradd --create-home appuser
WORKDIR /home/appuser/app
COPY requirements-app.txt .
RUN pip install --no-cache-dir -r requirements-app.txt
COPY app/src ./src
USER appuser
ENTRYPOINT ["python", "-m", "src.main"]
