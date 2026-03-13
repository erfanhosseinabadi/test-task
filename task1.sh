# Test task solution
# Calculate total bytes transferred per IP

awk '{sum[$1] += $10} END {for (ip in sum) print sum[ip] " bytes for " ip}' access.log.txt

# Explanation:
# $1 = IP address
# $10 = bytes transferred
# sum[$1] accumulates bytes for each IP
