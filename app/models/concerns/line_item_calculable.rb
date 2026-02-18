# frozen_string_literal: true

module LineItemCalculable
  extend ActiveSupport::Concern

  included do
    before_validation :calculate_totals
    validate :line_items_structure
  end

  def calculate_totals
    return if line_items.blank?

    calculated_subtotal = BigDecimal("0")
    calculated_vat = BigDecimal("0")

    line_items.each do |item|
      quantity = BigDecimal(item["quantity"].to_s)
      unit_price = BigDecimal(item["unit_price"].to_s)
      item_vat_rate = BigDecimal((item["vat_rate"] || vat_rate || 20.0).to_s)

      item_total = (quantity * unit_price).round(2)
      item_vat = (item_total * item_vat_rate / 100).round(2)

      calculated_subtotal += item_total
      calculated_vat += item_vat
    end

    self.subtotal = calculated_subtotal
    self.vat_amount = calculated_vat
    self.total = (calculated_subtotal + calculated_vat).round(2)
  end

  def add_line_item(description:, quantity:, unit_price:, vat_rate: nil)
    self.line_items ||= []
    self.line_items << {
      "description" => description,
      "quantity" => BigDecimal(quantity.to_s).to_f,
      "unit_price" => BigDecimal(unit_price.to_s).to_f,
      "vat_rate" => (vat_rate || self.vat_rate || 20.0).to_f
    }
    calculate_totals
  end

  def remove_line_item(index)
    return false if line_items.blank? || index >= line_items.length

    line_items.delete_at(index)
    calculate_totals
    true
  end

  def update_line_item(index, **attributes)
    return false if line_items.blank? || index >= line_items.length

    line_items[index].merge!(attributes.stringify_keys)
    calculate_totals
    true
  end

  def line_items_total
    return 0 if line_items.blank?

    line_items.sum do |item|
      BigDecimal(item["quantity"].to_s) * BigDecimal(item["unit_price"].to_s)
    end.round(2)
  end

  private

  def line_items_structure
    return if line_items.blank?

    unless line_items.is_a?(Array)
      errors.add(:line_items, "must be an array")
      return
    end

    line_items.each_with_index do |item, index|
      unless item.is_a?(Hash)
        errors.add(:line_items, "item #{index + 1} must be an object")
        next
      end

      %w[description quantity unit_price].each do |field|
        errors.add(:line_items, "item #{index + 1} missing #{field}") unless item.key?(field)
      end

      if item["quantity"].present? && BigDecimal(item["quantity"].to_s) < 0
        errors.add(:line_items, "item #{index + 1} quantity must be non-negative")
      end

      if item["unit_price"].present? && BigDecimal(item["unit_price"].to_s) < 0
        errors.add(:line_items, "item #{index + 1} unit_price must be non-negative")
      end
    end
  end
end
