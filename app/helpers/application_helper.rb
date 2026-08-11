module ApplicationHelper
  # Keeps the Clerk session JWT refreshed in the background.
  def clerk_js_script_tag
    frontend_api = Clerk::Utils.decode_publishable_key(Clerk.configuration.publishable_key).chop

    tag.script(
      "",
      async: true,
      crossorigin: "anonymous",
      data: { "clerk-publishable-key": Clerk.configuration.publishable_key },
      src: "https://#{frontend_api}/npm/@clerk/clerk-js@latest/dist/clerk.browser.js",
      type: "text/javascript"
    )
  end
end
