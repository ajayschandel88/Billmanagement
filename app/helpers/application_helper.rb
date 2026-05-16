# ─────────────────────────────────────────────────────────────────────────────
# app/helpers/application_helper.rb
# ─────────────────────────────────────────────────────────────────────────────
module ApplicationHelper
  # Format rupee amounts
  def inr(amount)
    "₹#{number_with_precision(amount, precision: 2, delimiter: ',')}"
  end

  # Profit color class
  def profit_class(amount)
    amount.to_d >= 0 ? "profit-positive" : "profit-negative"
  end

  # Payment type badge
  def payment_badge(type)
    content_tag(:span, type.upcase, class: "badge rounded-pill badge-#{type}")
  end

  # Status badge
  def status_badge(status)
    content_tag(:span, status.upcase, class: "badge rounded-pill badge-#{status}")
  end
end


# ─────────────────────────────────────────────────────────────────────────────
# app/views/users/sessions/new.html.erb   (Devise sign-in override)
# ─────────────────────────────────────────────────────────────────────────────
SIGN_IN_VIEW = <<~ERB
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>VegBiz – Sign In</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
  <style>
    * { font-family: 'Poppins', sans-serif; }
    body {
      min-height: 100vh;
      background: linear-gradient(135deg, #1a5c2a 0%, #2d8a46 50%, #4caf50 100%);
      display: flex; align-items: center; justify-content: center;
    }
    .login-card {
      background: #fff; border-radius: 16px; padding: 40px;
      width: 100%; max-width: 420px;
      box-shadow: 0 20px 60px rgba(0,0,0,.2);
    }
    .login-logo { font-size: 2rem; font-weight: 700; color: #1a5c2a; }
    .btn-vegbiz { background: #1a5c2a; color: #fff; border: none; font-weight: 600; padding: 10px; }
    .btn-vegbiz:hover { background: #2d8a46; color: #fff; }
    .form-control:focus { border-color: #2d8a46; box-shadow: 0 0 0 .2rem rgba(45,138,70,.15); }
  </style>
</head>
<body>
  <div class="login-card">
    <div class="text-center mb-4">
      <div class="login-logo">🥬 VegBiz</div>
      <p class="text-muted small">Vegetable Business Manager</p>
    </div>

    <%= form_for(resource, as: resource_name, url: session_path(resource_name)) do |f| %>
      <% if flash[:alert] %>
        <div class="alert alert-danger small mb-3"><%= flash[:alert] %></div>
      <% end %>

      <div class="mb-3">
        <%= f.label :email, class: "form-label fw-500 small" %>
        <%= f.email_field :email, autofocus: true, autocomplete: "email",
              class: "form-control", placeholder: "you@example.com" %>
      </div>

      <div class="mb-4">
        <%= f.label :password, class: "form-label fw-500 small" %>
        <%= f.password_field :password, autocomplete: "current-password",
              class: "form-control", placeholder: "••••••••" %>
      </div>

      <div class="mb-3">
        <%= f.check_box :remember_me, class: "form-check-input" %>
        <%= f.label :remember_me, "Remember me", class: "form-check-label small" %>
      </div>

      <%= f.submit "Sign In", class: "btn btn-vegbiz w-100" %>
    <% end %>

    <div class="text-center mt-3">
      <%= link_to "Forgot password?", new_user_password_path, class: "small text-muted" %>
    </div>

    <hr class="my-4">
    <div class="text-center text-muted" style="font-size:.75rem">
      Demo: owner@vegbiz.com / password123
    </div>
  </div>
</body>
</html>
ERB
