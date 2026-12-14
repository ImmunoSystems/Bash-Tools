# Telegram Notifications for Bash

A simple and reusable Telegram notification system for Bash scripts, compatible with Linux and Windows Subsystem for Linux (WSL).

This project provides an interactive setup script that configures a Telegram Bot and installs a reusable Bash function to send automated notifications directly to your Telegram account or group.

## Features

- Interactive Telegram Bot configuration.
- Automatic retrieval of Telegram Chat IDs.
- Support for individual conversations and groups.
- Local storage of credentials outside the project directory.
- Restricted file permissions for credential protection.
- Reusable `telegram_notify()` function.
- Automatic test notification after installation.
- Compatible with Linux and WSL.

## Project structure

```text
telegram-notifications/
├── setup_telegram.sh
├── README.md
├── .gitignore
├── .gitattributes
└── LICENSE
```

The setup script automatically creates the following directory in the user's home directory:

```text
~/.telegram_notifications/
├── .telegram_config
└── telegram_notify.sh
```

The configuration file stores the Telegram Bot Token and Chat ID. It is kept outside the Git repository to prevent accidental publication of credentials.

## Requirements

Before running the setup script, make sure the following components are available:

- Linux or Windows Subsystem for Linux (WSL).
- Bash.
- `curl`.
- Python 3.
- An active Telegram account.

The setup script checks for the required dependencies before proceeding.

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/telegram-notifications.git

cd telegram-notifications
```

Replace `YOUR_USERNAME` with your GitHub username.

Alternatively, download the repository as a ZIP file and extract it.

### 2. Make the setup script executable

```bash
chmod +x setup_telegram.sh
```

### 3. Run the installer

```bash
./setup_telegram.sh
```

The installer will guide you through the configuration process.

## Telegram Bot configuration

During installation, you will be asked to create a Telegram Bot.

### 1. Create a Bot using BotFather

1. Open Telegram.
2. Search for [@BotFather](https://t.me/BotFather).
3. Start a conversation.
4. Send `/newbot`.
5. Choose a name for your bot.
6. Choose a username ending in `bot`.
7. Copy the Bot Token provided by BotFather.

**Important:** Keep your Bot Token private. Anyone with access to this token can control your bot.

### 2. Retrieve your Chat ID

The setup script will guide you through retrieving your Telegram Chat ID.

For individual notifications:

1. Open a conversation with your newly created bot.
2. Send `/start`.
3. Return to the setup script.

For group notifications:

1. Add your bot to the desired Telegram group.
2. Send a message or an appropriate command in the group.
3. Follow the instructions displayed by the installer.

Depending on the bot's privacy settings, it may not receive ordinary group messages. In that case, use a command explicitly addressed to the bot, such as `/start@YourBotUsername`.

The installer retrieves the available Chat IDs and allows you to select the desired destination.

### 3. Test the integration

After configuration, the installer automatically sends a test notification.

If the message arrives successfully, your Telegram notification system is ready to use.

## Using Telegram notifications in Bash scripts

Once the setup is complete, you can use the notification function in any Bash script running under the same user account.

### 1. Load the notification function

Add the following line to your Bash script:

```bash
source "$HOME/.telegram_notifications/telegram_notify.sh"
```

### 2. Send a notification

Use `telegram_notify()` to send a message:

```bash
telegram_notify "Hello! Your script has finished."
```

### 3. Example: notification after an analysis pipeline

```bash
#!/usr/bin/env bash

source "$HOME/.telegram_notifications/telegram_notify.sh"

echo "Starting analysis..."

# Your analysis commands go here.

echo "Analysis completed!"

telegram_notify "RNA-seq analysis completed successfully!"
```

### 4. Example: notify when a pipeline fails

The function returns:

- `0` if Telegram confirms that the message was successfully sent.
- `1` if an error occurs.

This allows notifications to be integrated into conditional statements:

```bash
if your_analysis_command; then

    telegram_notify "Analysis completed successfully!"

else

    telegram_notify "ERROR: Analysis pipeline failed!"

fi
```

You can also use notifications to monitor long-running bioinformatics workflows, data processing, automated quality control, and other computational tasks.

## Reusing the configuration

The setup script can be executed again.

If an existing Telegram configuration is detected, the installer validates the stored Bot Token and asks whether you want to preserve the existing Chat ID or configure another destination.

Your credentials are stored locally and do not need to be entered every time you use the notification function.

## Security and credentials

This project follows a simple approach to credential protection.

The Telegram configuration is stored in:

```text
~/.telegram_notifications/.telegram_config
```

The setup script applies the following permissions:

| Resource | Permission |
|---|---|
| Configuration directory | `700` |
| Credential file | `600` |
| Notification function | `600` |

This restricts access to the current user under normal Linux filesystem permission rules.

**Security recommendations:**

- Never share your Bot Token.
- Never upload `.telegram_config` to GitHub.
- Do not include credentials directly in public scripts.
- Avoid enabling Bash debugging with `set -x` while handling credentials.
- If your Bot Token is exposed, revoke it through BotFather and configure a new one.

Note that the Bot Token is included in the Telegram API request URL and may be temporarily visible to other local processes with sufficient permissions.

## Troubleshooting

### The setup script cannot find curl or Python 3

Install the missing dependencies using your Linux distribution's package manager.

For Ubuntu and Debian:

```bash
sudo apt update
sudo apt install curl python3
```

### No Chat ID was found

Check that:

- You started a conversation with your bot.
- You sent `/start` or another message.
- You are using the correct Bot Token.
- The bot is able to receive the relevant message.

Telegram's `getUpdates` method retrieves pending updates. If another application consumes those updates, or if a webhook is configured for the bot, the setup script may not be able to retrieve them.

### The notification was not delivered

Check that:

- The Bot Token is valid.
- The Chat ID is correct.
- The bot has permission to send messages to the selected conversation.
- Your internet connection is working.

### Permission denied when running the setup script

Make the script executable:

```bash
chmod +x setup_telegram.sh
```

### Bash reports errors involving `\r`

This may happen when a shell script uses Windows CRLF line endings instead of Unix LF line endings.

Convert the file using:

```bash
sed -i 's/\r$//' setup_telegram.sh
```

When editing scripts in Visual Studio Code, select `LF` as the line-ending format.

## Limitations

- The notification function currently sends text messages only.
- Each notification uses a single configured destination Chat ID.
- The function requires an active internet connection.
- Notifications depend on the availability of the Telegram Bot API.
- Telegram's message length and delivery restrictions apply.

## License

This project is distributed under the license included in the repository.

## Acknowledgments

Developed as a lightweight tool for automating notifications in Bash workflows, with particular interest in computational biology and bioinformatics pipelines.

Contributions, suggestions, and bug reports are welcome.