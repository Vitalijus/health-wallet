require_relative "../services/parser/file_parser"

class HomeController < ApplicationController
  def index
  end

  def upload
    parser = Parser::FileParser.new(file: params[:file])
    if parser.file_is_valid?
      # FileParserJob.perform_later(file_content)

      flash[:notice] = "Thank you. File is uploaded."
    else
      parser.errors.each do |error_message|
        flash[:alert] ||= []
        flash[:alert] << error_message
      end
    end

    redirect_to patients_path
  end
end
