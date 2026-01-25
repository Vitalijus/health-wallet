module Parser
  class FileParser
    attr_reader :errors, :file

    CODE_NAME_MAP = {
      "8480-6" => "Blood Pressure (Systolic)",
      "8462-4" => "Blood Pressure (Diastolic)",
      "8867-4" => "Heart Rate",
      "8310-5" => "Body Temperature",
      "9279-1" => "Respiratory Rate",
      "2708-6" => "Oxygen Saturation",
      "29463-7" => "Body Weight",
      "8302-2" => "Body Height",
      "2339-0" => "Blood Glucose",
      "2093-3" => "Cholesterol"
    }.freeze

    def initialize(file:)
      @file = file
      @errors = []
    end

    def import_data
      content = read_file_safely

      parse_txt_to_array(content).each do |patient_data|
        # 1. Patient: find by name + dob + sex_at_birth, or create
        patient = Patient.find_or_create_by(name: patient_data[:name], dob: patient_data[:dob], sex_at_birth: format_gender(patient_data[:gender]))

        # 2. Assessment: find by reference within patient, or create
        assessment = patient.assessments.find_or_create_by(reference: patient_data[:reference])

        # 3. Observations: find by code within assessment, update or create
        patient_data[:observations].each do |observation|
          find_observation = assessment.observations.find_or_initialize_by(code: observation[:code])
          find_observation.value = observation[:value]
          find_observation.units = observation[:units]
          find_observation.name = CODE_NAME_MAP[observation[:code]]

          find_observation.save!
        end
      end
    end

    def file_is_valid?
      return true if is_present? && is_not_empty? && is_valid_type?
      false
    end

    private

    # SAFE FILE READ (ENCODING-PROOF)
    # for special characters like % or celsius symbol
    def read_file_safely
      raw = if @file.respond_to?(:read)
              @file.read
            else
              @file.to_s
            end

      raw.force_encoding("UTF-8").encode("UTF-8", invalid: :replace, undef: :replace, replace: "")
    ensure
      @file.rewind if @file.respond_to?(:rewind)
    end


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
        dob: parts[1],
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
        units: parts[2]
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
