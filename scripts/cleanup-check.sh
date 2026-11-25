#!/usr/bin/env bash
# Lists billable leftovers in the current region so you can confirm everything is destroyed.
# Usage: AWS_REGION=us-east-1 ./scripts/cleanup-check.sh
set -uo pipefail
R="${AWS_REGION:-us-east-1}"
echo "Region: $R"
echo "--- running EC2 instances";   aws ec2 describe-instances --region "$R" --filters Name=instance-state-name,Values=running,pending --query 'Reservations[].Instances[].[InstanceId,InstanceType,Tags[?Key==`Name`]|[0].Value]' --output table
echo "--- NAT gateways";            aws ec2 describe-nat-gateways --region "$R" --filter Name=state,Values=available --query 'NatGateways[].[NatGatewayId,VpcId]' --output table
echo "--- Elastic IPs";             aws ec2 describe-addresses --region "$R" --query 'Addresses[].[PublicIp,AllocationId,InstanceId]' --output table
echo "--- EKS clusters";            aws eks list-clusters --region "$R" --output table
echo "--- Load balancers";          aws elbv2 describe-load-balancers --region "$R" --query 'LoadBalancers[].[LoadBalancerName,Type]' --output table
echo "--- Unattached EBS volumes";  aws ec2 describe-volumes --region "$R" --filters Name=status,Values=available --query 'Volumes[].[VolumeId,Size]' --output table
echo "--- S3 buckets (global)";     aws s3 ls
