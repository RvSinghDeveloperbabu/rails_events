class IncomingWebhook < ApplicationRecord
  def handled?
    handled_at.present?
  end

  def mark_as_handled!(result:)
    update!(handled_at: Time.current, result: result)
  end
end
