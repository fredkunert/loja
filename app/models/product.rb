class Product < ApplicationRecord
  has_one_attached :image

  scope :active, -> { where(archived_at: nil) }

  validate :validate_image

  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
  validates :price, numericality: { greater_than: 0 }
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  private

  def validate_image
    return unless image.attached?

    unless %w[image/jpeg image/png image/webp].include?(image.blob.content_type)
      errors.add(:base, "Escolha uma imagem JPG, PNG ou WebP.")
    end
    errors.add(:base, "A imagem deve ter até 5 MB.") if image.blob.byte_size > 5.megabytes
  end
end