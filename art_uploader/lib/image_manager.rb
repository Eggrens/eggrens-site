require "mini_magick"

class ImageManager
    attr_reader :art_folder, :thumbnail_folder

    def initialize(art_folder, thumbnail_folder)
        @art_folder = art_folder
        @thumbnail_folder = thumbnail_folder
    end

    def get_image_path(filename)
        File.join(@art_folder, filename)
    end

    def get_thumbnail_path(id)
        File.join(@thumbnail_folder, "#{id}.jpg")
    end

    def image_exists?(filename)
        File.exist?(get_image_path(filename))
    end

    def write_image(file)
        filename = file[:filename]
        tempfile = file[:tempfile]

        File.open(get_image_path(filename), mode: 'wb') do |f|
            f.write(tempfile.read)
        end
    end

    def delete_image(filename)
        path = get_image_path(filename)

        if File.exist?(path)
            File.delete(path)
        end
    end

    def make_thumbnail(id, filename)
        path = get_image_path(filename)
        thumb_path = get_thumbnail_path(id)

        thumb = MiniMagick::Image.open(path)
        thumb.resize "300x"
        thumb.format "jpg"
        thumb.write thumb_path
    end

    def delete_thumbnail(id)
        path = get_thumbnail_path(id)

        if File.exist?(path)
            File.delete(path)
        end
    end

    def make_missing_thumbnails(arts)
        arts.each do |a|
            if a.thumbnail == "" && a.images.any?
                make_thumbnail(a.id, a.images.first[:file])
                a.thumbnail = "#{a.id}.jpg"
            end
        end
    end
end

# class ImageManager
#     def self.save_image(file)
#         # save tempfile to img folder
#         filename = file[:filename]
#         tempfile = file[:tempfile]
#         path = get_image_path(filename)

#         File.open(path, mode: 'wb') do |f|
#             f.write(tempfile.read)
#         end

#         NeocitiesConnection.add_image(path)
#     end

#     def self.delete_image(filename)
#         # delete file from img folder
#         path = get_image_path(filename)

#         if File.exist?(path)
#             File.delete(path)
#         end

#         NeocitiesConnection.remove_image(path)
#     end

#     def self.get_image_path(filename)
#         File.expand_path("../../public/img/#{filename}", __FILE__)
#     end

#     def self.image_exists?(filename)
#         File.exist?(self.get_image_path(filename))
#     end
# end