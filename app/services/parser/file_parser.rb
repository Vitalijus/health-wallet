module Parser
  class FileParser
    attr_reader :errors, :file

    def initialize(file:)
      @file = file
      @errors = []
    end

    def parse_content
      @file
    end

    def file_is_valid?
      return true if is_presence? && is_not_empty? && is_valid_type?
      false
    end

    private

    # Check for file presence
    def is_presence?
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
