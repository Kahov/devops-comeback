bash

echo '#!/bin/bash
echo "I am back. Date $(date)"
echo "System: $uname -a"' > hello.sh
chmod +x hello.sh
./hello.sh