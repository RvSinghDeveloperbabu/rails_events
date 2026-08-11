Rails.application.routes.draw do
  root "events#index"

  delete "sign_out", to: "sessions#destroy", as: :sign_out

  resources :events, only: [ :index, :show ], param: :tid do
    resource :vote, only: [ :create, :destroy ], controller: "votes"

    # Return leg of a Clerk handshake redirect always arrives as GET -
    # without this it 404s instead of bouncing back to the event.
    get "vote", to: redirect("/events/%{event_tid}", status: 302)
  end

  namespace :webhooks do
    post "clerk", to: "clerk#create"
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
