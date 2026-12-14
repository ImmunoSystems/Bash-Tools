
#!/usr/bin/env bash

# =============================================================================
# TELEGRAM NOTIFICATION SETUP
# =============================================================================
#
# PURPOSE:
# This script guides the user through the configuration of a Telegram Bot
# for sending automated notifications from Bash scripts.
#
# SUPPORTED SYSTEMS:
# - Linux
# - Windows Subsystem for Linux (WSL)
#
# REQUIREMENTS:
# - Bash
# - curl
# - Python 3
# - A Telegram account
#
# MAIN STEPS:
# 1. Check system dependencies.
# 2. Create a Telegram Bot using BotFather.
# 3. Store the Bot Token securely.
# 4. Retrieve the Telegram Chat ID.
# 5. Create a reusable notification function.
# 6. Send a test notification.
#
# IMPORTANT:
# Never share your Bot Token or upload your credentials to GitHub.
#
# =============================================================================

# =============================================================================
# STEP 0 — INITIAL INFORMATION
# =============================================================================

clear

echo "============================================================"
echo "           TELEGRAM NOTIFICATION SETUP"
echo "============================================================"
echo ""
echo "Welcome!"
echo ""
echo "This script will help you configure a Telegram Bot"
echo "to send automated notifications from Bash scripts."
echo ""
echo "The setup will be performed step by step."
echo ""
echo "Your Telegram credentials will be stored locally."
echo "They will NOT be included in the public scripts."
echo ""
echo "============================================================"
echo ""

# =============================================================================
# STEP 1 —CONFIGURATION DIRECTORIES
# =============================================================================

# Store Telegram configuration files inside the user's home directory.
# This location works on both Linux and WSL.

CONFIG_DIR="$HOME/.telegram_notifications"
CONFIG_FILE="$CONFIG_DIR/.telegram_config"

# =============================================================================
# STEP 2 — SYSTEM INFORMATION
# =============================================================================

echo "Detecting operating system..."
echo ""

if grep -qi microsoft /proc/version 2>/dev/null; then

    SYSTEM_TYPE="WSL"

elif [[ -f /etc/os-release ]]; then

    SYSTEM_TYPE="Linux"

else

    SYSTEM_TYPE="Unknown"

fi

echo "Detected environment: $SYSTEM_TYPE"
echo "Home directory: $HOME"
echo ""

# =============================================================================
# STEP 3 — CHECK REQUIRED DEPENDENCIES
# =============================================================================

echo "[STEP 3] Checking required dependencies..."
echo ""

# List of external programs required by this setup.
# command -v checks whether a program is available in the system PATH.

REQUIRED_COMMANDS=("curl" "python3" "grep" "sed")

MISSING_DEPENDENCIES=()

for COMMAND_NAME in "${REQUIRED_COMMANDS[@]}"; do

    if command -v "$COMMAND_NAME" >/dev/null 2>&1; then

        echo "[OK] $COMMAND_NAME is available."

    else

        echo "[MISSING] $COMMAND_NAME was not found."

        MISSING_DEPENDENCIES+=("$COMMAND_NAME")

    fi

done

echo ""


# Stop the setup if one or more dependencies are missing.

if [[ ${#MISSING_DEPENDENCIES[@]} -gt 0 ]]; then

    echo "ERROR: Required dependencies are missing."
    echo ""

    echo "Please install the missing programs before continuing:"

    for COMMAND_NAME in "${MISSING_DEPENDENCIES[@]}"; do
        echo " - $COMMAND_NAME"
    done

    echo ""
    exit 1

fi

# =============================================================================
# STEP 3.1 — DISPLAY SOFTWARE VERSIONS
# =============================================================================

echo "All required dependencies are available."
echo ""

echo "Detected software versions:"
echo ""

curl --version | sed -n '1p'
python3 --version
bash --version | sed -n '1p'

echo ""
echo "Dependency check completed successfully."
echo ""


# =============================================================================
# STEP 4 — CREATE AND CONFIGURE TELEGRAM BOT
# =============================================================================

echo "============================================================"
echo "[STEP 4] TELEGRAM BOT CONFIGURATION"
echo "============================================================"
echo ""

# ---------------------------------------------------------------------------
# STEP 4.1 — CREATE CONFIGURATION DIRECTORY
# ---------------------------------------------------------------------------

echo "Preparing the configuration directory..."

# Create the directory if it does not already exist.
mkdir -p "$CONFIG_DIR"

# Restrict directory access to the current user.
chmod 700 "$CONFIG_DIR"

echo "Configuration directory:"
echo "$CONFIG_DIR"
echo ""

# ---------------------------------------------------------------------------
# STEP 4.2 — CHECK FOR AN EXISTING CONFIGURATION
# ---------------------------------------------------------------------------

BOT_TOKEN=""

if [[ -f "$CONFIG_FILE" ]]; then

    echo "An existing Telegram configuration was found."

    # Load previously stored credentials.
    if ! source "$CONFIG_FILE"; then
    echo "ERROR: Could not load the existing Telegram configuration."
    echo "Please check the configuration file."
    exit 1
fi

    BOT_TOKEN="${TELEGRAM_BOT_TOKEN:-}"

    if [[ -n "$BOT_TOKEN" ]]; then

        echo "An existing Bot Token was detected."
        echo "The stored credentials will be preserved."

    fi

fi

# ---------------------------------------------------------------------------
# STEP 4.3 — CREATE A NEW TELEGRAM BOT IF NECESSARY
# ---------------------------------------------------------------------------

if [[ -z "$BOT_TOKEN" ]]; then

    echo ""
    echo "To create a Telegram Bot, follow these instructions:"
    echo ""
    echo "1. Open Telegram."
    echo "2. Search for @BotFather."
    echo "3. Start a conversation with BotFather."
    echo "4. Send the command: /newbot"
    echo "5. Choose a name for your bot."
    echo "6. Choose a username ending in 'bot'."
    echo "7. Copy the Bot Token provided by BotFather."
    echo ""
    echo "IMPORTANT:"
    echo "Keep your Bot Token private."
    echo "Anyone with this token can control your bot."
    echo ""

    read -rsp "Paste your Bot Token here: " BOT_TOKEN

    echo ""
    echo ""

    if [[ -z "$BOT_TOKEN" ]]; then

        echo "ERROR: No Bot Token was provided."
        exit 1

    fi

fi

# ---------------------------------------------------------------------------
# STEP 4.4 — VALIDATE BOT TOKEN
# ---------------------------------------------------------------------------

echo "Validating Telegram Bot Token..."
echo ""

# The getMe method checks whether the supplied token is valid.
# The API response also provides basic information about the bot.

if ! BOT_RESPONSE=$(curl -fsS \
    --max-time 20 \
    "https://api.telegram.org/bot${BOT_TOKEN}/getMe"); then

    echo "ERROR: Could not communicate with the Telegram API."
    echo "Check your internet connection and try again."
    exit 1

fi

# Extract the bot username from the JSON response.
# A valid response must contain "ok": true.

if ! BOT_USERNAME=$(python3 -c '
import json
import sys

try:
    response = json.load(sys.stdin)

    if not response.get("ok"):
        sys.exit(1)

    username = response.get("result", {}).get("username")

    if not username:
        sys.exit(1)

    print(username)

except (json.JSONDecodeError, AttributeError):
    sys.exit(1)
' <<< "$BOT_RESPONSE"); then

    echo "ERROR: The Bot Token is invalid."
    echo "Please check the token provided by BotFather."
    exit 1

fi

echo "Bot Token successfully validated!"
echo "Bot username: @${BOT_USERNAME}"
echo ""

# ---------------------------------------------------------------------------
# STEP 4.5 — STORE CREDENTIALS SECURELY
# ---------------------------------------------------------------------------

if [[ ! -f "$CONFIG_FILE" ]]; then

    echo "Saving Telegram credentials..."

    # umask 077 ensures that newly created files are accessible
    # only to the current user.

    (
        umask 077

        printf 'TELEGRAM_BOT_TOKEN=%q\n' "$BOT_TOKEN" \
            > "$CONFIG_FILE"

        printf 'TELEGRAM_CHAT_ID=""\n' \
            >> "$CONFIG_FILE"
    )

    chmod 600 "$CONFIG_FILE"

    echo "Credentials successfully stored."

else

    echo "Existing configuration preserved."

fi

echo ""
echo "Configuration file:"
echo "$CONFIG_FILE"

echo ""
echo "STEP 4 completed successfully!"
echo ""

# =============================================================================
# STEP 5 — RETRIEVE TELEGRAM CHAT ID
# =============================================================================

echo "============================================================"
echo "[STEP 5] TELEGRAM CHAT ID CONFIGURATION"
echo "============================================================"
echo ""

# ---------------------------------------------------------------------------
# STEP 5.1 — CHECK FOR AN EXISTING CHAT ID
# ---------------------------------------------------------------------------

EXISTING_CHAT_ID="${TELEGRAM_CHAT_ID:-}"

if [[ -n "$EXISTING_CHAT_ID" ]]; then

    echo "An existing Telegram Chat ID was found:"
    echo "$EXISTING_CHAT_ID"
    echo ""

    read -rp "Do you want to keep this Chat ID? [Y/n]: " KEEP_CHAT_ID

    if [[ "$KEEP_CHAT_ID" =~ ^[Nn]$ ]]; then
        EXISTING_CHAT_ID=""
    fi

fi

if [[ -n "$EXISTING_CHAT_ID" ]]; then

    CHAT_ID="$EXISTING_CHAT_ID"

    echo ""
    echo "Existing Chat ID will be preserved."

else

# ---------------------------------------------------------------------------
# STEP 5.2 — ASK THE USER TO START A CONVERSATION
# ---------------------------------------------------------------------------

echo "To retrieve your Telegram Chat ID, follow these instructions:"
echo ""
echo "1. Open Telegram."
echo "2. Find your newly created bot."
echo "3. Open the conversation with your bot."
echo "4. Send the following command:"
echo ""
echo "   /start"
echo ""
echo "If you want to receive notifications in a group:"
echo "1. Add your bot to the Telegram group."
echo "2. Send a message in that group."
echo ""
echo "The script will now retrieve the available conversations."
echo ""

read -rp "Press ENTER after sending your message to the bot..."

# ---------------------------------------------------------------------------
# STEP 5.3 — REQUEST UPDATES FROM TELEGRAM
# ---------------------------------------------------------------------------

echo ""
echo "Retrieving Telegram updates..."
echo ""

# getUpdates retrieves messages received by the bot.
# The response is returned in JSON format.

if ! UPDATES_RESPONSE=$(curl -fsS \
    --max-time 20 \
    "https://api.telegram.org/bot${BOT_TOKEN}/getUpdates"); then

    echo "ERROR: Could not retrieve Telegram updates."
    echo "Check your internet connection and try again."
    exit 1

fi

# ---------------------------------------------------------------------------
# STEP 5.4 — EXTRACT AVAILABLE CHAT IDS
# ---------------------------------------------------------------------------

# Python is used to parse the JSON response.
# Chat IDs are extracted from messages received by the bot.
#
# dict.fromkeys() removes duplicate IDs while preserving their order.

mapfile -t CHAT_IDS < <(
    python3 -c '
import json
import sys

try:
    response = json.load(sys.stdin)

    if not response.get("ok"):
        sys.exit(1)

    chat_ids = []

    for update in response.get("result", []):

        message = update.get("message")

        if not message:
            message = update.get("edited_message")

        if message:
            chat = message.get("chat", {})
            chat_id = chat.get("id")

            if chat_id is not None:
                chat_ids.append(str(chat_id))

    for chat_id in dict.fromkeys(chat_ids):
        print(chat_id)

except (json.JSONDecodeError, AttributeError):
    sys.exit(1)
' <<< "$UPDATES_RESPONSE"
)

# ---------------------------------------------------------------------------
# STEP 5.5 — CHECK WHETHER ANY CHAT ID WAS FOUND
# ---------------------------------------------------------------------------

if [[ ${#CHAT_IDS[@]} -eq 0 ]]; then

    echo "ERROR: No Telegram Chat ID was found."
    echo ""
    echo "Please check the following:"
    echo "- You sent /start to your bot."
    echo "- Your bot received the message."
    echo "- You are using the correct Bot Token."
    echo ""
    echo "Run the setup script again after sending a new message."
    exit 1

fi

# ---------------------------------------------------------------------------
# STEP 5.6 — SELECT THE DESTINATION CHAT
# ---------------------------------------------------------------------------

echo "Available Telegram Chat IDs:"
echo ""

if [[ ${#CHAT_IDS[@]} -eq 1 ]]; then

    # Automatically select the Chat ID if only one is available.

    CHAT_ID="${CHAT_IDS[0]}"

    echo "A single conversation was detected."
    echo "Chat ID: $CHAT_ID"

else

    # Allow the user to choose when multiple conversations are available.

    for i in "${!CHAT_IDS[@]}"; do

        echo "$((i + 1)). ${CHAT_IDS[$i]}"

    done

    echo ""

    while true; do

        read -rp "Select the destination conversation: " CHAT_SELECTION

        if [[ "$CHAT_SELECTION" =~ ^[0-9]+$ ]] &&
           (( CHAT_SELECTION >= 1 && CHAT_SELECTION <= ${#CHAT_IDS[@]} )); then

            CHAT_ID="${CHAT_IDS[$((CHAT_SELECTION - 1))]}"
            break

        fi

        echo "Invalid selection. Please choose one of the listed numbers."

    done

fi

fi

# ---------------------------------------------------------------------------
# STEP 5.7 — SAVE THE CHAT ID
# ---------------------------------------------------------------------------

echo ""
echo "Saving Telegram configuration..."

# Write a temporary configuration file first.
# This avoids leaving a partially written configuration if the process fails.

CONFIG_TEMP="${CONFIG_FILE}.tmp"

(
    umask 077

    printf 'TELEGRAM_BOT_TOKEN=%q\n' "$BOT_TOKEN" > "$CONFIG_TEMP"
    printf 'TELEGRAM_CHAT_ID=%q\n' "$CHAT_ID" >> "$CONFIG_TEMP"
)

chmod 600 "$CONFIG_TEMP"

# Replace the previous configuration atomically.
mv -f "$CONFIG_TEMP" "$CONFIG_FILE"

echo "Telegram configuration successfully updated."
echo ""
echo "Selected Chat ID: $CHAT_ID"
echo "Configuration file: $CONFIG_FILE"
echo ""
echo "STEP 5 completed successfully!"
echo ""

# =============================================================================
# STEP 6 — CREATE REUSABLE TELEGRAM NOTIFICATION FUNCTION
# =============================================================================

echo "============================================================"
echo "[STEP 6] CREATING TELEGRAM NOTIFICATION FUNCTION"
echo "============================================================"
echo ""

# ---------------------------------------------------------------------------
# STEP 6.1 — DEFINE THE NOTIFICATION SCRIPT
# ---------------------------------------------------------------------------

# This file will contain the reusable telegram_notify() function.
# It can be loaded by any other Bash script using the source command.

NOTIFY_SCRIPT="$CONFIG_DIR/telegram_notify.sh"

echo "Creating reusable notification function..."
echo ""

# ---------------------------------------------------------------------------
# STEP 6.2 — WRITE THE NOTIFICATION FUNCTION
# ---------------------------------------------------------------------------

# A temporary file is used to avoid leaving an incomplete script
# if the installation is interrupted.

NOTIFY_TEMP="${NOTIFY_SCRIPT}.tmp"

cat > "$NOTIFY_TEMP" <<'EOF'
#!/usr/bin/env bash

# =============================================================================
# TELEGRAM NOTIFICATION FUNCTION
# =============================================================================
#
# PURPOSE:
# Provides a reusable function to send messages through the Telegram Bot API.
#
# USAGE:
# source "$HOME/.telegram_notifications/telegram_notify.sh"
# telegram_notify "Your message here"
#
# REQUIREMENTS:
# - Bash
# - curl
# - Python 3
# - A valid Telegram configuration file
#
# =============================================================================

# ---------------------------------------------------------------------------
# LOAD TELEGRAM CREDENTIALS
# ---------------------------------------------------------------------------

TELEGRAM_CONFIG="$HOME/.telegram_notifications/.telegram_config"

if [[ ! -f "$TELEGRAM_CONFIG" ]]; then
    echo "ERROR: Telegram configuration file not found." >&2
    return 1 2>/dev/null || exit 1
fi

if ! source "$TELEGRAM_CONFIG"; then
    echo "ERROR: Could not load Telegram configuration." >&2
    return 1 2>/dev/null || exit 1
fi

# ---------------------------------------------------------------------------
# VALIDATE CONFIGURATION
# ---------------------------------------------------------------------------

if [[ -z "${TELEGRAM_BOT_TOKEN:-}" ]]; then
    echo "ERROR: Telegram Bot Token is missing." >&2
    return 1 2>/dev/null || exit 1
fi

if [[ -z "${TELEGRAM_CHAT_ID:-}" ]]; then
    echo "ERROR: Telegram Chat ID is missing." >&2
    return 1 2>/dev/null || exit 1
fi

# ---------------------------------------------------------------------------
# CHECK REQUIRED DEPENDENCIES
# ---------------------------------------------------------------------------

for COMMAND_NAME in curl python3; do

    if ! command -v "$COMMAND_NAME" >/dev/null 2>&1; then
        echo "ERROR: Required command '$COMMAND_NAME' was not found." >&2
        return 1 2>/dev/null || exit 1
    fi

done

# ---------------------------------------------------------------------------
# DEFINE THE NOTIFICATION FUNCTION
# ---------------------------------------------------------------------------

telegram_notify() {

    local MESSAGE="${1:-}"
    local API_RESPONSE

    # Check whether a message was provided.
    if [[ -z "$MESSAGE" ]]; then
        echo "ERROR: No message was provided." >&2
        return 1
    fi

    # Send the message through the Telegram Bot API.

    if ! API_RESPONSE=$(curl -fsS \
        --max-time 20 \
        -X POST \
        "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
        --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
        --data-urlencode "text=${MESSAGE}"); then

        echo "ERROR: Could not send Telegram notification." >&2
        return 1

    fi

    # Verify whether Telegram accepted the message.

    if ! python3 -c '
import json
import sys

try:
    response = json.load(sys.stdin)

    if not response.get("ok"):
        sys.exit(1)

except (json.JSONDecodeError, AttributeError):
    sys.exit(1)
' <<< "$API_RESPONSE"; then

        echo "ERROR: Telegram API rejected the notification." >&2
        return 1

    fi

    return 0

}

EOF

# ---------------------------------------------------------------------------
# STEP 6.3 — SET FILE PERMISSIONS
# ---------------------------------------------------------------------------

# Restrict access to the notification script to the current user.

chmod 600 "$NOTIFY_TEMP"

# ---------------------------------------------------------------------------
# STEP 6.4 — INSTALL THE NOTIFICATION SCRIPT
# ---------------------------------------------------------------------------

# Replace the previous version only after the new file has been written.

mv -f "$NOTIFY_TEMP" "$NOTIFY_SCRIPT"

echo "Notification function successfully created."
echo ""
echo "Installed file:"
echo "$NOTIFY_SCRIPT"
echo ""

echo "STEP 6 completed successfully!"
echo ""

# =============================================================================
# STEP 7 — SEND TEST NOTIFICATION
# =============================================================================

echo "============================================================"
echo "[STEP 7] TESTING TELEGRAM NOTIFICATIONS"
echo "============================================================"
echo ""

# ---------------------------------------------------------------------------
# STEP 7.1 — LOAD THE NOTIFICATION FUNCTION
# ---------------------------------------------------------------------------

echo "Loading Telegram notification function..."

# The source command loads telegram_notify() into the current Bash session.

if ! source "$NOTIFY_SCRIPT"; then

    echo "ERROR: Could not load the notification function."
    exit 1

fi

echo "Notification function successfully loaded."
echo ""

# ---------------------------------------------------------------------------
# STEP 7.2 — PREPARE TEST MESSAGE
# ---------------------------------------------------------------------------

# This message confirms that the Telegram integration is working.

TEST_MESSAGE="Telegram Notification Setup

Congratulations!

Your Telegram Bot has been successfully configured.

The notification system is ready to be used in your Bash scripts.

Environment: $SYSTEM_TYPE
Date: $(date '+%Y-%m-%d %H:%M:%S')

Status: SUCCESS"

# ---------------------------------------------------------------------------
# STEP 7.3 — SEND TEST MESSAGE
# ---------------------------------------------------------------------------

echo "Sending test notification..."
echo ""

if telegram_notify "$TEST_MESSAGE"; then

    echo "Test notification successfully sent!"

else

    echo "ERROR: Test notification could not be sent."
    echo ""
    echo "Please check your Telegram configuration and try again."
    exit 1

fi

# ---------------------------------------------------------------------------
# STEP 7.4 — DISPLAY COMPLETION MESSAGE
# ---------------------------------------------------------------------------

echo ""
echo "============================================================"
echo "       TELEGRAM SETUP COMPLETED SUCCESSFULLY!"
echo "============================================================"
echo ""
echo "Your Telegram notification system is ready."
echo ""
echo "Notification function:"
echo "$NOTIFY_SCRIPT"
echo ""
echo "Configuration directory:"
echo "$CONFIG_DIR"
echo ""
echo "You can now use Telegram notifications in any Bash script."
echo ""
echo "============================================================"
echo ""
