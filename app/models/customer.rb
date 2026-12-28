class Customer < ApplicationRecord
  has_many :orders
  has_secure_password

  normalizes :email, with: ->(email) { email.strip.downcase }
  normalizes :cpf, with: ->(cpf) { cpf.gsub(/\D/, "") }

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true,
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :cpf, presence: true, uniqueness: true,
            format: { with: /\A\d{11}\z/ }
  validates :password, length: { minimum: 8 }, if: -> { password.present? }
end