class AiChatController < ApplicationController
  protect_from_forgery with: :null_session

  def index
  end

  def chat
    user_message = params[:message]

    # --- Gemini API call ---
    require "net/http"
    require "json"

    url = URI("https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=#{ENV['GEMINI_API_KEY']}")
    http = Net::HTTP.new(url.host, url.port)
    http.use_ssl = true

    request = Net::HTTP::Post.new(url, { "Content-Type" => "application/json" })
    request.body = {
      contents: [
        {
          role: "user",
          parts: [{ text: user_message }]
        }
      ]
    }.to_json

    response = http.request(request)
    result = JSON.parse(response.body)
    Rails.logger.info("Gemini API Response: #{result.inspect}")

    # Extract reply safely
    bot_reply = if result.dig("candidates", 0, "content", "parts", 0, "text")
                  result["candidates"][0]["content"]["parts"][0]["text"]
                else
                  "⚠️ Debug: #{result.to_json}"
                end

    render json: { reply: bot_reply }
  rescue => e
    render json: { reply: "⚠️ Error: #{e.message}" }
  end
end
