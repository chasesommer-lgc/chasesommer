---
inclusion: manual
---
# EC2 Deployment Command

Run from `projects/QueryAId/streamlit_app/`:

```bash
python3 -c "import py_compile; py_compile.compile('app.py', doraise=True)" && tar czf /tmp/queryaid-app.tar.gz --exclude='__pycache__' --exclude='.streamlit/secrets.toml' --exclude='.DS_Store' . && scp -o StrictHostKeyChecking=no -o ConnectTimeout=10 -i ~/.ssh/hackathon-queryaid.pem /tmp/queryaid-app.tar.gz ec2-user@52.86.26.83:/tmp/ && ssh -o StrictHostKeyChecking=no -i ~/.ssh/hackathon-queryaid.pem ec2-user@52.86.26.83 "sudo bash -c 'rm -rf /opt/queryaid/app/* && tar xzf /tmp/queryaid-app.tar.gz -C /opt/queryaid/app && cd /opt/queryaid/app && docker build -t queryaid-streamlit:latest . 2>&1 | tail -2 && docker stop queryaid && docker rm queryaid && docker run -d --name queryaid --restart unless-stopped -p 443:443 -p 8502:8502 -e AWS_REGION=us-east-1 -e AWS_DEFAULT_REGION=us-east-1 -e STRANDS_KNOWLEDGE_BASE_ID=JWYSKRRGHC -v /etc/nginx/ssl/cert.pem:/app/cert.pem:ro -v /etc/nginx/ssl/key.pem:/app/key.pem:ro -v /opt/queryaid/app/.streamlit/secrets.toml:/app/.streamlit/secrets.toml:ro queryaid-streamlit:latest streamlit run app.py --server.port=443 --server.headless=true --server.address=0.0.0.0 --server.sslCertFile=/app/cert.pem --server.sslKeyFile=/app/key.pem && echo DONE'" 2>&1 | tail -3
```

## What it does

1. Syntax-checks `app.py`
2. Creates a tarball of the streamlit app (excluding secrets/cache)
3. SCPs the tarball to the EC2 instance
4. SSHs in and: extracts to `/opt/queryaid/app/`, rebuilds Docker image, stops/removes old container, starts new container with TLS certs and secrets mounted

## Key details

- EC2 IP: `52.86.26.83`
- SSH key: `~/.ssh/hackathon-queryaid.pem`
- Container runs Streamlit on port 443 with native TLS (self-signed cert)
- Secrets mounted from `/opt/queryaid/app/.streamlit/secrets.toml`
- Health check on port 8502
