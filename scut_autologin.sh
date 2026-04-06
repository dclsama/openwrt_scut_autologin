#!/bin/sh
USER_ACCOUNT="your account"
USER_PASSWORD="your password"

WAN_INTERFACE="wlan1"
WLAN_USER_IP=$(ifconfig $WAN_INTERFACE 2>/dev/null | grep -oE 'inet addr:[0-9.]+' | cut -d: -f2)
WLAN_USER_MAC=$(ifconfig $WAN_INTERFACE 2>/dev/null | grep -oE 'HWaddr [0-9a-f:]+' | cut -d' ' -f2 | tr -d ':')
WLAN_AC_IP="192.168.53.174"

if [ -z "$WLAN_USER_IP" ]; then
    echo "错误：无法从接口 $WAN_INTERFACE 获取IP地址。"
    echo "请检查：1. 接口名称是否正确？ 2. 是否已连接到校园网？"
    exit 1
fi
if [ -z "$USER_ACCOUNT" ] || [ -z "$USER_PASSWORD" ]; then
    echo "错误：请先编辑此脚本，设置您的账号(USER_ACCOUNT)和密码(USER_PASSWORD)。"
    exit 1
fi

LOGIN_URL="https://192.168.53.229:802/eportal/portal/login?callback=dr1003&login_method=1&user_account=${USER_ACCOUNT}&user_password=${USER_PASSWORD}&wlan_user_ip=${WLAN_USER_IP}&wlan_user_ipv6=&wlan_user_mac=${WLAN_USER_MAC}&wlan_ac_ip=${WLAN_AC_IP}&wlan_ac_name=&jsVersion=4.1.3&terminal_type=1&lang=zh-cn&v=7180&lang=zh"

echo "正在尝试登录，账号: $USER_ACCOUNT, IP: $WLAN_USER_IP ..."
RESPONSE=$(curl -s -k -X GET "$LOGIN_URL" \
  -H "accept: */*" \
  -H "accept-language: zh-CN,zh;q=0.9" \
  -H "cookie: Hm_lvt_cad45348d1fdf49a7a9a1f8b99526616=1774953646" \
  -H "referer: https://192.168.53.229/" \
  -H "sec-ch-ua: \"Chromium\";v=\"146\", \"Not-A.Brand\";v=\"24\", \"Google Chrome\";v=\"146\"" \
  -H "sec-ch-ua-mobile: ?0" \
  -H "sec-ch-ua-platform: \"Windows\"" \
  -H "sec-fetch-dest: script" \
  -H "sec-fetch-mode: no-cors" \
  -H "sec-fetch-site: same-site" \
  -H "user-agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36" \
  2>&1)

echo "服务器响应: $RESPONSE"
if echo "$RESPONSE" | grep -q '"result":"1"'; then
    echo "认证成功！"
    exit 0
elif echo "$RESPONSE" | grep -q "已在线"; then
    echo "当前账号已在线。"
    exit 0
else
    echo "认证可能失败，请检查响应信息。"
    exit 1
fi