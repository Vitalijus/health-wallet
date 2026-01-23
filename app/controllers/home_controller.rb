require_relative "../services/parser/file_parser"

class HomeController < ApplicationController
  def index
  end

  def upload
    uploaded_file = params[:file]

    if uploaded_file
      file_content = uploaded_file.read
      file_parser = Parser::FileParser.new(content: file_content)

      if file_parser.parse_content
        flash[:notice] = "Thank you. File is uploaded."
        return redirect_to patients_path
      else
        flash[:notice] = "Error message."
        return redirect_to patients_path
      end
    else
      flash[:alert] = "File is missing. Please upload a file."
      return redirect_to patients_path
    end

  end
end
