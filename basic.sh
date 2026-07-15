set -x

# Clean up all existing devices
ip netns delete HOST01
rm /var/run/netns/HOST01
# ip link delete br01
ip link delete HOST01-net0

# Create a bridge device
# ip link add name br01 type bridge
# Make it activated
# ip link set dev br01 up

# Create network namespace with specified name.
ip netns add HOST01

# Make its loopback interface up.
ip -n HOST01 link set lo up

# Create a cable which connects net0 and HOST01-net0
ip link add net0 netns HOST01 type veth peer name HOST01-net0
# Activate net0 in HOST01
ip -n HOST01 link set net0 up
# Connect the cable to br01(switch)
# ip link set HOST01-net0 master br01
# Activate HOST01-net0
ip link set HOST01-net0 up

ip address add "192.168.100.1/24" dev HOST01-net0
ip -n HOST01 address add "192.168.100.2/24" dev net0

ip netns exec HOST01 python3 ./echo_server.py
