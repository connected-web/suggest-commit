# Suggest Commit

This script suggests a commit message based on the changes in your Git repository using OpenAI's ChatGPT API.

Usage:
```bash
suggest-commit
```

## Prerequisites

Add an OPENAI_API_TOKEN to your environment variables. You can get an API token from [OpenAI](https://platform.openai.com/signup).

```bash
export OPENAI_API_TOKEN="your_openai_api_token"
```

## Installation

```bash
git clone git@github.com:connected-web/suggest-commit.git
cd suggest-commit
```

To make the `suggest-commit` command available globally, you can create an alias in your shell configuration file.

```bash
echo 'alias suggest-commit="$(pwd)/suggest-commit.sh"' >> ~/.bashrc
source ~/.bashrc
```

If you are using Zsh, you can add the alias to your `.zshrc` file instead:

```bash
```zsh
echo 'alias suggest-commit="$(pwd)/suggest-commit.sh"' >> ~/.zshrc
source ~/.zshrc
```


## Usage
```bash
git add --all
suggest-commit
```
