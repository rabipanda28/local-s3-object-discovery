mkdir -p ~/data-pipeline-local
cd ~/data-pipeline-local
python3 -m venv venv
source venv/bin/activate
export PREFECT_API_URL="http://127.0.0.1:4200/api"
