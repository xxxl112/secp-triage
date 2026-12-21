#!/bin/bash
cd "$(dirname "$0")" || exit 1
sh ./install.sh
echo
printf "按任意键关闭窗口..."
read -n 1 -s -r
echo
