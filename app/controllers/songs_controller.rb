class SongsController < ApplicationController
  before_action :authorize_request

  def index
    songs = if params[:media_type] == "video"
      Song.where(media_type: "video")
    else
      Song.all
    end
    render json: songs.map { |song| song_json(song) }
  end

  def create
    song = Song.new(song_params)
    if params[:file].present?
      song.file.attach(params[:file])
    end
    song.save!
    render json: song_json(song)
  end

  private

  def song_params
    params.permit(:title, :artist, :media_type, :genre)
  end

  def song_json(song)
    {
      id: song.id,
      title: song.title,
      artist: song.artist,
      media_type: song.media_type,
      genre: song.genre,
      file_url: song.file.attached? ? url_for(song.file) : nil,
      created_at: song.created_at,
      updated_at: song.updated_at
    }
  end

  def authorize_request
    auth_header = request.headers["Authorization"] || request.headers["HTTP_AUTHORIZATION"]
    token = auth_header&.split(" ")&.last&.strip
    if token.blank?
      auth_keys = request.headers.env.keys.grep(/AUTH/)
      Rails.logger.info("SongsController#authorize_request missing_token auth_header_present=#{auth_header.present?} auth_keys=#{auth_keys}")
      return render json: { error: "Unauthorized" }, status: :unauthorized
    end
    decoded = JWT.decode(token, "SECRET_KEY", true, { algorithm: "HS256" })[0]
  rescue => e
    Rails.logger.info("SongsController#authorize_request auth_header_present=#{auth_header.present?} token_present=#{token.present?} error=#{e.class}")
    render json: { error: "Unauthorized" }, status: :unauthorized
  end
end
