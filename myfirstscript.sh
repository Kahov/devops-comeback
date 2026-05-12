cat > hello.sh << 'EOF'
#!/bin/bash
# My first script back
echo "I am back. Date: $(date)"
echo "System: $(uname -a)"
EOF
chmod +x hello.sh
./hello.sh