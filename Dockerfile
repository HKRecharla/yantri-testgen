# YantriIntelli API Test Case Generator
# Multi-stage Dockerfile for production deployment

FROM python:3.11-slim as backend

WORKDIR /app

# Install dependencies
COPY backend/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy backend code
COPY backend/ .

# Create outputs directory
RUN mkdir -p outputs

# Expose port
EXPOSE 5000

# Production server
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "4", "--timeout", "120", "server:app"]

# --- Full Stack with Nginx ---
FROM nginx:alpine as production

# Install Python and pip
RUN apk add --no-cache python3 py3-pip supervisor

WORKDIR /app

# Copy Python dependencies
COPY backend/requirements.txt .
RUN pip3 install --break-system-packages --no-cache-dir -r requirements.txt

# Copy backend
COPY backend/ /app/backend/
RUN mkdir -p /app/backend/outputs

# Copy frontend
COPY frontend/ /usr/share/nginx/html/

# Nginx configuration
RUN rm /etc/nginx/conf.d/default.conf
COPY nginx.conf /etc/nginx/conf.d/

# Supervisor configuration
COPY supervisord.conf /etc/supervisord.conf

EXPOSE 80

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisord.conf"]
