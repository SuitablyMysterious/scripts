set -uo pipefail

PQ_KEX='mlkem768x25519-sha256|sntrup761x25519-sha512(@openssh.com)?'

ssh -V

echo "supported PQS key exchange algorithms:"
echo $(ssh -Q kex | grep -E "^($PQ_KEX)$")

HOST="${1:-localhost}"

echo "localhost supported keyex algorithms"
ssh -G "$HOST" | awk '/^kexalgorithms /{print $2}' | tr ',' '\n' | grep -E "^($PQ_KEX)$" # apparently should work
