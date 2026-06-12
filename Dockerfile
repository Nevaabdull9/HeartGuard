FROM python:3.12-slim


WORKDIR /app


COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt


COPY src/logistic_model.pkl .
COPY src/scaler.pkl .
COPY src/app/ app/
COPY config.ini .
COPY static/ static/
COPY templates/ templates/

ENV FLASK_APP=app/routes.py
ENV FLASK_RUN_HOST=0.0.0.0
ENV FLASK_RUN_PORT=5000

EXPOSE 5000

CMD ["flask", "run"]
