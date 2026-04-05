from flask import Flask, jsonify, render_template_string
import os

app = Flask(__name__)

HTML = """
<!DOCTYPE html>
<html>
<head><title>CI/CD Demo App</title>
<style>
  body { font-family: sans-serif; background: #0d1117; color: #c9d1d9; display: flex;
         justify-content: center; align-items: center; min-height: 100vh; margin: 0; }
  .card { background: #161b22; border: 1px solid #30363d; border-radius: 12px;
          padding: 40px; text-align: center; max-width: 500px; }
  h1 { color: #58a6ff; } .badge { background: #238636; color: #fff;
  padding: 6px 16px; border-radius: 20px; font-size: 14px; display: inline-block; margin-top: 10px; }
  .meta { color: #8b949e; font-size: 13px; margin-top: 20px; }
</style></head>
<body><div class="card">
  <h1>🚀 CI/CD Pipeline Demo</h1>
  <p>Deployed via Jenkins → AWS EC2</p>
  <span class="badge">✅ Build Passing</span>
  <div class="meta">
    <p>Version: {{ version }}</p>
    <p>Environment: {{ env }}</p>
    <p>Build: {{ build }}</p>
  </div>
</div></body></html>
"""

@app.route("/")
def index():
    return render_template_string(HTML,
        version=os.getenv("APP_VERSION", "1.0.0"),
        env=os.getenv("DEPLOY_ENV", "production"),
        build=os.getenv("BUILD_NUMBER", "local")
    )

@app.route("/health")
def health():
    return jsonify({"status": "healthy", "version": os.getenv("APP_VERSION", "1.0.0")}), 200

@app.route("/api/info")
def info():
    return jsonify({
        "app": "cicd-demo",
        "version": os.getenv("APP_VERSION", "1.0.0"),
        "environment": os.getenv("DEPLOY_ENV", "production"),
        "build_number": os.getenv("BUILD_NUMBER", "local")
    })

if __name__ == "__main__":
    port = int(os.getenv("PORT", 5000))
    app.run(host="0.0.0.0", port=port)
