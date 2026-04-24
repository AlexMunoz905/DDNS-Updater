# Cloudflare DDNS Updater
# Alex Munoz
# alex@napend.com
# 04-24-2026

# Variables
source tokens.txt

# Current IP Checker
CURRENT_IP=$(curl -s https://1.1.1.1/cdn-cgi/trace | grep -E '^ip=' | cut -d= -f2)

# Update each record
for record_name in "${!RECORDS[@]}"; do
  record_id="${RECORDS[$record_name]}"
  
  # Get existing IP from Cloudflare
  EXISTING_IP=$(curl -s "https://api.cloudflare.com/client/v4/zones/$CLOUDFLARE_ZONE_ID/dns_records/$record_id" \
    -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
    | grep -o '"content":"[^"]*"' | head -1 | cut -d'"' -f4)
  
  if [ "$CURRENT_IP" = "$EXISTING_IP" ]; then
    echo "✓ $record_name — already up to date ($CURRENT_IP)"
    continue
  fi
  
  # Update the record
  RESPONSE=$(curl -s -X PATCH "https://api.cloudflare.com/client/v4/zones/$CLOUDFLARE_ZONE_ID/dns_records/$record_id" \
    -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
    -H "Content-Type: application/json" \
    --data "{\"content\": \"$CURRENT_IP\"}")
 
  curl -s \
  --form-string "token=$PUSHOVER_API_TOKEN" \
  --form-string "user=$PUSHOVER_USER_TOKEN" \
  --form-string "message=$record_name updated from $EXISTING_IP to $CURRENT_IP" \
  https://api.pushover.net/1/messages.json

  SUCCESS=$(echo "$RESPONSE" | grep -o '"success":true')
  
  if [ -n "$SUCCESS" ]; then
    echo "✓ $record_name — updated $EXISTING_IP → $CURRENT_IP"
  else
    echo "✗ $record_name — FAILED to update"
    echo "$RESPONSE"
      curl -s \
  	--form-string "token=$PUSHOVER_API_TOKEN" \
  	--form-string "user=$PUSHOVER_USER_TOKEN" \
  	--form-string "message=Napend DNS Records Update FAILURE: $RESPONSE" \
  	https://api.pushover.net/1/messages.json
  fi
done

