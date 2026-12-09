Rails.application.routes.draw do
  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks",
    registrations: "users/registrations"
  }

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "paginas#inicio"

  resource :perfil, only: [ :edit, :update ], controller: "perfis"

  namespace :admin do
    resources :users, only: [ :index, :edit, :update ]
    resources :equipamentos, only: [ :index, :new, :create, :edit, :update ], param: :slug
    resources :users, only: [ :index, :edit, :update, :destroy ]
  end

  resources :equipamentos, only: [ :index, :show ], param: :slug

  resources :academias, only: [ :index, :show, :new, :create, :edit, :update ] do
    get :entorno, on: :member
    resources :observacoes, only: [ :new, :create, :edit, :update ]
  end

  get "privacidade", to: "paginas#privacidade"
  get "termos", to: "paginas#termos"
  get "quem-somos", to: "paginas#quem_somos", as: :quem_somos

  resources :imagens, only: %i[index show create destroy], path: "galeria"

  get "moderacao", to: "moderacao/painel#index", as: :moderacao

  namespace :moderacao do
    resources :fotos, only: [] do
      member do
        patch :aprovar
        patch :recusar
      end
    end

    resources :academias, only: [] do
      patch :publicar, on: :member
    end

    resources :observacoes, only: [] do
      patch :publicar, on: :member
    end
  end

  resources :rotinas, only: [ :index, :show ], param: :slug

  if Rails.env.development?
    mount LetterOpenerWeb::Engine, at: "/letter_opener"
  end
end
