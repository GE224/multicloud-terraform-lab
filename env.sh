# Run in every new terminal:  source env.sh
# Keeps the large provider downloads out of OneDrive.
export TF_DATA_DIR="$HOME/.terraform-data/multicloud-terraform-lab"
mkdir -p "$TF_DATA_DIR"
echo "TF_DATA_DIR=$TF_DATA_DIR"
