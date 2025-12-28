# YantriIntelli - API Test Case Generator

<div align="center">

![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)
![Python](https://img.shields.io/badge/python-3.9+-yellow.svg)

**Transform your API endpoints into comprehensive test suites in seconds**

[Demo](#demo) • [Features](#features) • [Installation](#installation) • [Deployment](#deployment) • [API Reference](#api-reference)

</div>

---

## 🚀 Overview

YantriIntelli API Test Case Generator is a lightweight, AI-powered tool that automatically generates comprehensive test cases from API curl commands or endpoint details. Perfect for QA engineers, developers, and testing teams who want to accelerate their testing process.

### Why YantriIntelli?

- ⚡ **Instant Generation** - 50+ test cases in under 60 seconds
- 🤖 **AI-Powered** - Uses Claude AI for intelligent test scenario generation  
- 📊 **Export Ready** - Download as Excel or CSV
- 🔒 **Complete Coverage** - Functional, security, integration, database, and more
- 🎯 **User-Friendly** - Simple UI, just paste your curl and go

---

## ✨ Features

### Test Categories Covered

| Category | Description |
|----------|-------------|
| **Functional** | Positive/negative flows, boundary values, data validation |
| **Non-Functional** | Performance, security, scalability, reliability |
| **Integration** | Third-party services, external systems |
| **Database** | CRUD operations, data integrity, transactions |
| **Authentication** | Auth flows, token validation, permissions |
| **Error Handling** | Error codes, error messages, edge cases |
| **Sync/Async** | Synchronous/asynchronous operations, callbacks |
| **Queue/Messaging** | Message queues, event handling |
| **Mocking** | Mock responses, service virtualization |
| **Upstream/Downstream** | Service dependencies, consumers |
| **Logging/Monitoring** | Log entries, metrics, alerts |
| **Migration** | Data migration, version compatibility |
| **Rate Limiting** | Throttling, quota limits |
| **Caching** | Cache behavior, invalidation |
| **Security** | SQL injection, XSS, CSRF, auth bypass |

### Test Case Fields

Each generated test case includes:
- Test Case ID
- Category
- Test Scenario
- Test Case Name
- Description
- Priority (P1-P4)
- Severity (Critical/High/Medium/Low)
- Preconditions
- Test Steps
- Test Data
- Expected Result
- Actual Result
- Status
- Bug ID
- Automation Status
- Remarks

---

## 📦 Installation

### Prerequisites

- Python 3.9+
- Anthropic API Key ([Get one here](https://console.anthropic.com))
- Docker (optional, for containerized deployment)

### Quick Start

```bash
# Clone the repository
git clone https://github.com/yantriintelli/api-test-generator.git
cd api-test-generator

# Copy environment template
cp .env.example .env

# Add your Anthropic API key to .env
nano .env

# Run the application
chmod +x run.sh
./run.sh dev
```

Open your browser to `http://localhost:8000`

### Manual Installation

```bash
# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r backend/requirements.txt

# Set environment variable
export ANTHROPIC_API_KEY=your-key-here

# Start backend
cd backend
python server.py

# In another terminal, serve frontend
cd frontend
python3 -m http.server 8000
```

---

## 🐳 Docker Deployment

### Development Mode

```bash
# Start with hot-reload
docker-compose --profile dev up --build
```

- Frontend: http://localhost:3000
- Backend API: http://localhost:5000

### Production Mode

```bash
# Build and start production container
docker-compose --profile prod up -d --build
```

- Application: http://localhost

### Stop Containers

```bash
docker-compose --profile dev --profile prod down
```

---

## ☁️ Cloud Deployment

### Deploy to Railway

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.app/new)

1. Connect your GitHub repository
2. Add environment variable: `ANTHROPIC_API_KEY`
3. Deploy!

### Deploy to Render

1. Create a new Web Service
2. Connect your repository
3. Build Command: `pip install -r backend/requirements.txt`
4. Start Command: `cd backend && gunicorn --bind 0.0.0.0:$PORT server:app`
5. Add environment variable: `ANTHROPIC_API_KEY`

### Deploy to AWS (ECS/Fargate)

```bash
# Build Docker image
docker build -t yantri-testgen .

# Tag for ECR
docker tag yantri-testgen:latest <account>.dkr.ecr.<region>.amazonaws.com/yantri-testgen:latest

# Push to ECR
docker push <account>.dkr.ecr.<region>.amazonaws.com/yantri-testgen:latest

# Deploy with ECS (use your task definition)
aws ecs update-service --cluster your-cluster --service yantri-testgen --force-new-deployment
```

### Deploy to Vercel + Railway

For a serverless approach:
- Deploy frontend to Vercel
- Deploy backend to Railway
- Update `API_BASE` in frontend to point to Railway URL

---

## 🔌 API Reference

### Health Check

```http
GET /api/health
```

Response:
```json
{
  "status": "healthy",
  "service": "YantriIntelli Test Generator"
}
```

### Parse cURL

```http
POST /api/parse-curl
Content-Type: application/json

{
  "curl": "curl -X POST 'https://api.example.com/users' -H 'Authorization: Bearer token'"
}
```

### Generate Test Cases

```http
POST /api/generate
Content-Type: application/json

{
  "curl": "curl -X POST ...",
  "format": "xlsx",
  "additionalContext": "This API creates user accounts"
}
```

Or with manual input:

```http
POST /api/generate
Content-Type: application/json

{
  "method": "POST",
  "url": "https://api.example.com/users",
  "headers": {
    "Authorization": "Bearer token",
    "Content-Type": "application/json"
  },
  "body": "{\"name\": \"John\"}",
  "format": "xlsx",
  "additionalContext": "User creation API"
}
```

Response:
```json
{
  "success": true,
  "message": "Generated 52 test cases",
  "filename": "testcases_20241215_143022.xlsx",
  "test_case_count": 52,
  "categories": ["FUNCTIONAL", "SECURITY", "DATABASE", ...],
  "download_url": "/api/download/testcases_20241215_143022.xlsx"
}
```

### Download File

```http
GET /api/download/{filename}
```

### Preview Test Cases

```http
POST /api/preview
Content-Type: application/json

{
  "curl": "curl -X POST ..."
}
```

---

## 🏗️ Project Structure

```
yantri-testgen/
├── backend/
│   ├── server.py          # Flask API server
│   ├── requirements.txt   # Python dependencies
│   └── outputs/           # Generated files directory
├── frontend/
│   └── index.html         # React-based UI (single file)
├── docs/
│   └── (documentation)
├── Dockerfile             # Multi-stage Docker build
├── docker-compose.yml     # Docker Compose configuration
├── nginx.conf             # Nginx reverse proxy config
├── supervisord.conf       # Process manager config
├── run.sh                 # Development script
├── .env.example           # Environment template
└── README.md
```

---

## 🧪 Testing

### Test the Backend

```bash
# Health check
curl http://localhost:5000/api/health

# Generate test cases
curl -X POST http://localhost:5000/api/generate \
  -H "Content-Type: application/json" \
  -d '{
    "curl": "curl -X GET https://api.example.com/users",
    "format": "xlsx"
  }'
```

### Run Unit Tests

```bash
cd backend
python -m pytest tests/ -v
```

---

## ⚙️ Configuration

### Environment Variables

| Variable | Required | Description |
|----------|----------|-------------|
| `ANTHROPIC_API_KEY` | Yes | Your Anthropic API key |
| `FLASK_ENV` | No | `development` or `production` |
| `HOST` | No | Server host (default: `0.0.0.0`) |
| `PORT` | No | Server port (default: `5000`) |

---

## 🛡️ Security Considerations

- Never commit your `.env` file
- Use environment variables in production
- Consider rate limiting for public deployments
- Implement authentication for enterprise use

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing`)
5. Open a Pull Request

---

## 📄 License

MIT License - feel free to use this in your projects!

---

## 🙏 Support

- 📧 Email: support@yantriintelli.com
- 🐛 Issues: [GitHub Issues](https://github.com/yantriintelli/api-test-generator/issues)
- 💬 Discord: [Join our community](https://discord.gg/yantriintelli)

---

<div align="center">

**Built with ❤️ by YantriIntelli**

[yantriintelli.com](https://yantriintelli.com)

</div>
