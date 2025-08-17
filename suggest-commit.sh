#!/bin/bash

# Ensure the API key is set
if [ -z "$OPENAI_API_TOKEN" ]; then
  echo "Error: OPENAI_API_TOKEN is not set."
  exit 1
fi

# Get the diff of staged changes
DIFF=$(git diff --cached)

if [ -z "$DIFF" ]; then
  echo "No staged changes found. Please stage files with 'git add' first."
  exit 1
fi

# Construct prompt
PROMPT="Suggest a concise and clear git commit message based on the following diff:\n\n$DIFF"

# Encode the diff to avoid JSON parsing issues
ENCODED_DIFF=$(echo "$DIFF" | base64)

# Call OpenAI API
RESPONSE=$(curl -s https://api.openai.com/v1/chat/completions \
  -H "Authorization: Bearer $OPENAI_API_TOKEN" \
  -H "Content-Type: application/json" \
  -d "$(jq -n \
    --arg model "gpt-4" \
    --arg prompt "$(echo "$ENCODED_DIFF" | base64 --decode | sed 's/"/\\"/g')" \
    '{
      model: $model,
      temperature: 0.5,
      messages: [
        {
          role: "system",
          content: "You are a helpful assistant that writes excellent git commit messages."
        },
        {
          role: "user",
          content: "Suggest a concise and clear git commit message based on the following git diff:\n\n\($prompt)"
        }
      ]
    }'
  )"
)

# Extract commit message
SUGGESTED_MESSAGE=$(echo "$RESPONSE" | jq -r '.choices[0].message.content // empty' | head -n 1)

if [ -z "$SUGGESTED_MESSAGE" ]; then
  echo "❌ Failed to get a commit message from ChatGPT."
  echo "🔎 Raw response from API:"
  echo "$RESPONSE" | jq
  exit 1
fi

# Show the suggestion
echo -e "\nSuggested commit message:"
echo "----------------------------------------"
echo "$SUGGESTED_MESSAGE"
echo "----------------------------------------"
echo -n "Do you want to use this commit message? [y/N]: "
read -r CONFIRM

if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
  git commit -m "$SUGGESTED_MESSAGE"
else
  echo "Aborted. No commit was made."
  exit 0
fi
