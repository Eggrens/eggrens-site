require 'json'
require_relative 'art'
# require_relative 'image_manager'

class Gallery
    attr_reader :updated, :arts, :json_path

    def initialize(json_path)
        @json_path = json_path

        if File.exist?(@json_path)
            json = File.read(json_path)
            data = JSON.parse(json, { symbolize_names: true })
            @updated = data[:updated]
            @arts = data[:arts].map { |a| Art.new(**a) }
        else
            @updated = Date.today.to_s
            @arts = []
        end

        @highest_id = -1
        if @arts.any?
            @highest_id = @arts.last.id.to_i
        end
    end

    def find_art(id)
        @arts.find { |a| a.id == id }
    end

    def add_art(title, date, tags, images)
        art_hash = {
            id: get_next_id.to_s,
            title: title,
            date: date,
            tags: tags
        }
        art = Art.new(**art_hash)

        images.each do |i|
            art.add_image(i)
        end

        @arts << art
        return art
    end

    def delete_art(id)
        @arts.delete_if { |a| a.id == id }
    end

    def set_art(id, art)
        index = @arts.index { |a| a.id == id }

        if index.nil?
            raise ArgumentError.new("Art with ID #{id} does not exist.")
        end

        @arts[index] = art
    end

    def image_taken?(filename)
        @arts.each do |a|
            if a.has_image?(filename)
                return true
            end
        end

        return false
    end

    def save_gallery
        @updated = Date.today.to_s

        gallery_hash = {
            updated: @updated,
            arts: []
        }

        @arts.each do |a|
            art_hash = {
                id: a.id,
                title: a.title,
                date: a.date,
                tags: a.tags,
                thumbnail: a.thumbnail,
                images: a.images
            }
            gallery_hash[:arts] << art_hash
        end

        json = JSON.pretty_generate(gallery_hash)
        File.write(@json_path, json)
    end

    private

    def get_next_id
        @highest_id += 1
    end
end