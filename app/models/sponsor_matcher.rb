# frozen_string_literal: true

class SponsorMatcher
  def self.match(sponsor)
    identifier = sponsor['bioguideId'].to_s.strip.upcase
    if identifier.present?
      matches = Representative.where(bioguide_id: identifier).limit(2).to_a
      return matches.one? ? matches.first : nil if matches.any?
    end

    key = sponsor_name_key(sponsor)
    return if key.nil?

    match_by_name(key, identifier)
  end

  def self.match_by_name(key, identifier)
    matches = Representative.all.select { |representative| name_matches?(representative.name, key) }
    return unless matches.one?

    representative = matches.first
    representative if compatible_id?(representative, identifier)
  end

  def self.compatible_id?(representative, identifier)
    identifier.blank? || representative.bioguide_id.blank? || representative.bioguide_id.casecmp?(identifier)
  end

  def self.sponsor_name_key(sponsor)
    first = sponsor['firstName'].presence
    last = sponsor['lastName'].presence
    return [name_words(first).first, name_words(last)] if first && last

    name = sponsor['fullName'].to_s.sub(/\s*\[.*\]\s*\z/, '').sub(/\A\s*(?:Rep|Sen|Representative|Senator)\.?\s+/i, '')
    if name.include?(',')
      parts = name.split(',').map(&:strip)
      return comma_name_key(parts)
    end
    words = name_words(name)
    [words.first, [words.last]] if words.length >= 2
  end

  def self.comma_name_key(parts)
    first_words = name_words(parts[1])
    last_words = name_words(parts[0])
    [first_words.first, last_words] if first_words.any? && last_words.any?
  end

  def self.name_words(name)
    words = I18n.transliterate(name.to_s).downcase.scan(/[a-z]+/)
    words.shift while %w[rep representative sen senator].include?(words.first)
    words.pop while %w[jr sr ii iii iv].include?(words.last)
    words
  end

  def self.name_matches?(name, key)
    words = name_words(name)
    words.length > key.last.length && words.first == key.first && words.last(key.last.length) == key.last
  end

  private_class_method :match_by_name, :compatible_id?, :sponsor_name_key, :comma_name_key, :name_words, :name_matches?
end
