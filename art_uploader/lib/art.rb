require_relative 'image_manager'

class Art
    attr_accessor :id, :title, :date, :tags, :thumbnail
    attr_reader :images

    def initialize(id:, title:, date:, tags:, images: [], thumbnail: "")
        @id = id
        @title = title
        @date = date
        @tags = tags
        @images = images
        @thumbnail = thumbnail
    end

    def add_image(image)
        image_hash = {
            type: image[:type] == "image/png" ? "image" : "anim",
            file: image[:name],
            caption: image[:caption]
        }
        @images << image_hash
    end

    def remove_image(filename: nil)
        if filename.nil?
            # if filename not specified, pops image from array
            image = @images.pop
        else
            # find the first image with the filename, and delete it from array
            image = @images.find { |i| i[:file] == filename }
            @images.delete(image)
        end
    end

    def remove_all_images
        @images.length.times do
            remove_image
        end
    end

    def set_image(index, image)
        @images[index] = image
    end

    def has_image?(filename)
        @images.any? { |i| i[:file] == filename }
    end
end