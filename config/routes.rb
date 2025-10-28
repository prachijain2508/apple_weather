Rails.application.routes.draw do
  root 'weather#new'
  get '/weather', to: 'weather#show'
  post '/weather', to: 'weather#create'
end
