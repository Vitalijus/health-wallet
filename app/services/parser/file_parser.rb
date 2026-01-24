module Parser
  class FileParser
    attr_reader :errors, :file

    def initialize(file:)
      @file = file
      @errors = []
    end

    def parse_content
      parse_txt_to_array(@file)
    end

    def file_is_valid?
      return true if is_present? && is_not_empty? && is_valid_type?
      false
    end

    private

    # Parse txt file to get an array of hashes:
    # [{:name=>"John Doe", :birthdate=>"1985-03-15", :gender=>"M", :reference=>"REF-2024-003",
    # :observations=>[{:code=>"2093-3", :value=>190.0, :unit=>"mg/dL"}]}]
    def parse_txt_to_array(content)
      lines = content.lines.map(&:strip).reject(&:empty?)
      result = []
      current_patient = nil

      lines.each do |line|
        parts = line.split("|")

        if parts.length == 4
          current_patient = patient_line(parts)
          result << current_patient
        elsif parts.length == 3 && current_patient
          observation_line(current_patient, parts)
        end
      end

      result
    end

    # e.g. John Doe|1985-03-15|M|REF-2024-003
    def patient_line(parts)
      {
        name: parts[0],
        birthdate: parts[1],
        gender: parts[2],
        reference: parts[3],
        observations: []
      }
    end

    # e.g. 2093-3|190|mg/dLc
    def observation_line(current_patient, parts)
      current_patient[:observations] << {
        code: parts[0],
        value: parts[1].to_f,
        unit: parts[2]
      }
    end

    def format_gender(gender)
      return "Male" if gender == "M"
      return "Female" if gender == "F"
      gender
    end

    # Check for file present
    def is_present?
      return true if @file.present?

      error_message("File is not present.")
      false
    end

    # If file is present but blank
    def is_not_empty?
     return true if @file.present? && @file.read.present?

     error_message("File is empty.")
     false
    end

    # Must be .txt file
    def is_valid_type?
     return true if @file.present? && File.extname(@file.original_filename) == ".txt"

     error_message("File must be a .txt file.")
     false
    end

    # Aggregate errors
    def error_message(message)
      @errors << message
    end
  end
end
