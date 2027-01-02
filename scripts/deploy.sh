
#!/bin/bash
# SwitchFlow Blue-Green Deployment Script

NGINX_CONFIG="nginx/default.conf"
BLUE="blue"
GREEN="green"

# Step 1: Detect the currently active environment
if grep -q "server blue:5000;" "$NGINX_CONFIG"; then
    ACTIVE=$BLUE
    INACTIVE=$GREEN
elif grep -q "server green:5000;" "$NGINX_CONFIG"; then
    ACTIVE=$GREEN
    INACTIVE=$BLUE
else
    echo "Error: Could not identify the active environment."
    exit 1
fi

echo "Currently active environment: $ACTIVE"
echo "Target environment: $INACTIVE"

# Step 2: Set target URL and expected version
if [ "$INACTIVE" = "$BLUE" ]; then
    TARGET_URL="http://localhost:5001/health"
    EXPECTED_VERSION="1.0"
else
    TARGET_URL="http://localhost:5002/health"
    EXPECTED_VERSION="2.0"
fi

echo "Checking health of $INACTIVE environment..."

# Step 3: Check target environment health and version
TARGET_RESPONSE=$(curl --fail --silent --max-time 5 "$TARGET_URL")
if [ $? -ne 0 ]; then
    echo "Target environment is unhealthy. Deployment stopped."
    exit 1
fi

echo "$TARGET_RESPONSE"

TARGET_VERSION=$(echo "$TARGET_RESPONSE" | grep -o '"version":"[^"]*"' | cut -d '"' -f 4)
if [ "$TARGET_VERSION" != "$EXPECTED_VERSION" ]; then
    echo "Target version mismatch. Deployment stopped."
    exit 1
fi

echo "Target environment is healthy."

# Step 4: Back up current Nginx configuration
BACKUP_CONFIG=$(mktemp)
if ! cp "$NGINX_CONFIG" "$BACKUP_CONFIG"; then
    echo "Could not back up Nginx configuration."
    rm -f "$BACKUP_CONFIG"
    exit 1
fi

# Rollback function
rollback() {
    echo "Rolling back to $ACTIVE..."

    cp "$BACKUP_CONFIG" "$NGINX_CONFIG"

    if docker compose exec -T nginx nginx -t; then
        docker compose exec -T nginx nginx -s reload
    else
        echo "WARNING: Restored configuration failed validation."
    fi

    rm -f "$BACKUP_CONFIG"
}
# Step 5: Switch traffic to the inactive environment
sed -i "s/server ${ACTIVE}:5000;/server ${INACTIVE}:5000;/" "$NGINX_CONFIG"
echo "Switching traffic from $ACTIVE to $INACTIVE..."

# Step 6: Validate Nginx configuration
echo "Validating Nginx configuration..."

if docker compose exec -T nginx nginx -t; then

    echo "Nginx configuration is valid."

    # Step 7: Reload Nginx
    if docker compose exec -T nginx nginx -s reload; then

        echo "Nginx reloaded successfully."

        # Step 8: Verify the expected version through Nginx
        echo "Verifying deployment through Nginx..."
        DEPLOYMENT_SUCCESS=false
        for ATTEMPT in 1 2 3 4 5; do
            ACTUAL_RESPONSE=$(curl --fail --silent --max-time 5 http://localhost:8080/health)
            ACTUAL_VERSION=$(echo "$ACTUAL_RESPONSE" | grep -o '"version":"[^"]*"' | cut -d '"' -f 4)
            echo "Health check attempt $ATTEMPT: Version $ACTUAL_VERSION"

            if [ "$ACTUAL_VERSION" = "$EXPECTED_VERSION" ]; then
                DEPLOYMENT_SUCCESS=true
                break
            fi

            sleep 2
        done

        if [ "$DEPLOYMENT_SUCCESS" = true ]; then

            echo "Deployment successful!"
            echo "Active environment: $INACTIVE"
            echo "Active version: $EXPECTED_VERSION"

            rm -f "$BACKUP_CONFIG"

        else

            echo "Post-deployment verification failed."
            echo "Expected version: $EXPECTED_VERSION"
            echo "Actual version: $ACTUAL_VERSION"

            rollback
            exit 1

        fi

    else

        echo "Nginx reload failed."
        rollback
        exit 1

    fi

else

    echo "Nginx configuration validation failed."
    rollback
    exit 1

fi
