# Project: Arnold's BCS Technologies - Number Guess Battle
# A simple game where the player guesses a number (1-6) with AI-generated hints

import:python {
    import google.generativeai as genai
    import os
    import random
};

with entry {
    # Configure Gemini API
    genai.configure(api_key=os.getenv("GEMINI_API_KEY", "your-api-key-here"));
    model = genai.GenerativeModel("gemini-1.5-flash");

    # Game setup
    secret_number = random.randint(1, 6);
    max_attempts = 3;
    attempts = 0;
    won = false;

    std.out("Welcome to Number Guess Battle! Guess the secret number between 1 and 6.");
    std.out("You have ", max_attempts, " attempts.");

    # Main game loop
    while (attempts < max_attempts && !won) {
        # Get player input
        guess = std.input("Enter your guess (1-6): ").to_int();
        attempts += 1;

        # Validate input
        if (guess < 1 || guess > 6) {
            std.out("Invalid guess! Please choose a number between 1 and 6.");
            attempts -= 1;  # Don't count invalid guesses
            continue;
        }

        # Check guess and get AI hint
        if (guess == secret_number) {
            won = true;
            std.out("Correct! You guessed the number in ", attempts, " attempt(s)!");
        } else {
            # Generate AI hint
            prompt = "The player's guess is " + str(guess) + " and the secret number is " + str(secret_number) + ". Provide a short hint (e.g., 'Too high' or 'Too low') without revealing the number.";
            try {
                response = model.generate_content(prompt);
                if (response && hasattr(response, "text")) {
                    std.out(response.text);
                } else {
                    std.out(guess > secret_number ? "Too high!" : "Too low!");
                }
            } catch e {
                std.out("Error getting AI hint: ", str(e));
                std.out(guess > secret_number ? "Too high!" : "Too low!");
            }
            if (attempts < max_attempts) {
                std.out("Attempts remaining: ", max_attempts - attempts);
            }
        }
    }

    # Game over: Generate AI message
    if (won) {
        prompt = "The player won Number Guess Battle in " + str(attempts) + " attempt(s). Generate a short, encouraging message.";
    } else {
        prompt = "The player lost Number Guess Battle. The secret number was " + str(secret_number) + ". Generate a short, encouraging message to try again.";
    }
    try {
        response = model.generate_content(prompt);
        if (response && hasattr(response, "text")) {
            std.out(response.text);
        } else {
            std.out(won ? "Great job winning!" : "Better luck next time!");
        }
    } catch e {
        std.out("Error getting AI message: ", str(e));
        std.out(won ? "Great job winning!" : "Better luck next time!");
    }
}