#!/usr/bin/env bash
# Verifies EKS cluster health. Usage: ./verify-cluster.sh <cluster-name> [region]
set -uo pipefail
CLUSTER="${1:-my-eks-cluster}"
REGION="${2:-${AWS_REGION:-us-east-1}}"
ok()   { printf '\033[32m[ OK ]\033[0m %s\n' "$*"; }
fail() { printf '\033[31m[FAIL]\033[0m %s\n' "$*"; RC=1; }
RC=0

STATUS=$(aws eks describe-cluster --name "$CLUSTER" --region "$REGION" --query 'cluster.status' --output text 2>/dev/null)
[ "$STATUS" = "ACTIVE" ] && ok "cluster status: ACTIVE" || fail "cluster status: ${STATUS:-not found}"

aws eks update-kubeconfig --name "$CLUSTER" --region "$REGION" >/dev/null 2>&1 && ok "kubeconfig updated" || fail "could not update kubeconfig"

kubectl get --raw='/readyz' >/dev/null 2>&1 && ok "API server /readyz" || fail "API server not ready"

NOT_READY=$(kubectl get nodes --no-headers 2>/dev/null | awk '$2!="Ready"' | wc -l)
TOTAL=$(kubectl get nodes --no-headers 2>/dev/null | wc -l)
[ "$TOTAL" -gt 0 ] && [ "$NOT_READY" -eq 0 ] && ok "nodes Ready: $TOTAL/$TOTAL" || fail "nodes not ready ($NOT_READY of $TOTAL)"

BAD=$(kubectl get pods -n kube-system --no-headers 2>/dev/null | awk '$3!="Running" && $3!="Completed"' | wc -l)
[ "$BAD" -eq 0 ] && ok "all kube-system pods Running" || { fail "$BAD kube-system pods unhealthy"; kubectl get pods -n kube-system; }

kubectl get deploy coredns -n kube-system >/dev/null 2>&1 && ok "CoreDNS deployed" || fail "CoreDNS missing"

echo; kubectl get nodes -o wide
exit $RC
