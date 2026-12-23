require 'sinatra'
require 'sinatra/content_for'
require 'sinatra/json'
require 'json'
require_relative 'lib/gallery'
require_relative 'lib/image_manager'

enable :sessions

on_start do
    GALLERY_JSON_PATH = File.expand_path('../../site/_data/gallery.json', __FILE__)
    ART_FOLDER = File.expand_path('../../site/assets/images/gallery/art', __FILE__)
    THUMBNAIL_FOLDER = File.expand_path('../../site/assets/images/gallery/thumbnails', __FILE__)

    $gallery = Gallery.new(GALLERY_JSON_PATH)
    $image_manager = ImageManager.new(ART_FOLDER, THUMBNAIL_FOLDER)
    puts "Generating missing thumbnails, this might take a while..."
    $image_manager.make_missing_thumbnails($gallery.arts)
    puts "Done! Uploader is ready to go"
end

helpers do
    def delete_art_button(id)
        "<form method='post' action='/art/#{id}/delete' onsubmit='return confirm(\"Are you sure you want to delete this art?\");'>" \
            "<button class='delete-button' type='submit'>Delete</button>" \
        "</form>"
    end

    def create_art_link
        "<a href='/art/create'>Create New Art</a>"
    end

    def edit_art_link(id)
        "<a href='/art/#{id}/edit'>Edit</a>"
    end

    def view_art_link(id)
        "<a href='/art/#{id}'>View</a>"
    end

    def back_art_link(id)
        "<a href='/art/#{id}'>Back to View Page...</a>"
    end

    def back_gallery_link
        "<a href='/'>Back to Gallery...</a>"
    end

    def img_embed(dir, file)
        "<img class='art-image' src='/#{dir}/#{file}' />"
    end

    def thumb_embed(file)
        "<img class='art-thumb' src='/thumb/#{file}' />"
    end

    def set_art(id)
        @art = $gallery.find_art(id)
        if @art.nil?
            halt(404)
        end
    end

    def set_messages
        @error_msg = session[:error_msg]
        @success_msg = session[:success_msg]
    end

    def clear_messages
        session[:error_msg] = nil
        session[:success_msg] = nil
    end

    def process_images(files, images)
        duplicate_files = []

        files.each do |f|
            if $image_manager.image_exists?(f[:filename]) && $gallery.image_taken?(f[:filename])
                duplicate_files << f[:filename]
            else
                $image_manager.write_image(f)
            end
        end

        if duplicate_files.any?
            images.delete_if { |i| duplicate_files.include?(i[:name]) }
            session[:error_msg] = "The following images are already taken by existing artworks: #{duplicate_files.to_s}. These images were not written."
        end

        return images
    end

    def generate_thumbnail(art)
        if art.images.any?
            $image_manager.make_thumbnail(art.id, art.images.first[:file])
            art.thumbnail = "#{art.id}.jpg"
        else
            $image_manager.delete_thumbnail(art.id)
            art.thumbnail = ""
        end
    end
end

# page not found
not_found do
    status 404
    erb :'not_found'
end

get '/' do
    set_messages
    @gallery = $gallery
    erb :gallery
end

get '/art/create' do
    erb :'arts/create'
end

# params = {
#   title:      art title
#   date:       art date
#   tags:       art tags
#   file[]:     image files
#   images[]:   image information
#       name:       image filename
#       type:       image file type
#       caption:    image caption
# }
post '/art/create' do
    p params
    files = params[:file] || []
    images = process_images(files, params[:images] || [])
    art = $gallery.add_art(params[:title], params[:date], params[:tags], images)
    generate_thumbnail(art)

    redirect to("/art/#{art.id}")
end

# art view page
get '/art/:id' do |id|
    set_art(id)
    set_messages
    erb :'arts/show'
end

# art edit page
get '/art/:id/edit' do |id|
    set_art(id)
    set_messages
    erb :'arts/edit'
end

# params = {
#   title:      art title
#   date:       art date
#   tags:       art tags
#   images[]:   image information
#       name:       image filename
#       type:       image file type
#       caption:    image caption
# }
post '/art/:id/edit' do |id|
    set_art(id)

    @art.title = params[:title]
    @art.date = params[:date]
    @art.tags = params[:tags]

    images = params[:images] || []
    images.each_with_index do |img, i|
        img_hash = {
            type: img[:type],
            file: img[:name],
            caption: img[:caption]
        }
        @art.set_image(i, img_hash)
    end

    generate_thumbnail(@art)

    session[:success_msg] = "Art successfully edited."

    redirect to("/art/#{id}")
end

# upload images to an existing art
post '/art/:id/image-upload' do |id|
    p params
    set_art(id)

    files = params[:file] || []
    images = process_images(files, params[:images] || [])

    images.each do |i|
        @art.add_image(i)
    end

    generate_thumbnail(@art)

    redirect to("/art/#{id}/edit")
end

# delete an image from an existing art
post '/art/:id/image-delete' do |id|
    set_art(id)
    @art.remove_image(filename: params[:filename])
    $image_manager.delete_image(params[:filename])

    generate_thumbnail(@art)

    redirect to("/art/#{id}/edit")
end

# delete art via form
post '/art/:id/delete' do |id|
    set_art(id)

    @art.images.each do |i|
        $image_manager.delete_image(i[:file])
    end

    $image_manager.delete_thumbnail(id)
    $gallery.delete_art(id)
    session[:success_msg] = "#{@art.title} was deleted."
    redirect to('/')
end

get '/img/*.*' do |file, ext|
    send_file $image_manager.get_image_path("#{file}.#{ext}")
end

get '/thumb/*.jpg' do |id|
    send_file $image_manager.get_thumbnail_path(id)
end

get '/save-gallery' do
    $gallery.save_gallery
    session[:success_msg] = "Gallery saved!"
    redirect to('/')
end

# get '/upload-gallery' do
#     result = NeocitiesConnection.push_changes($gallery.json_path)

#     if result[:success]
#         puts "Neocities Push successful"
#         session[:success_msg] = "Gallery uploaded successfully!"
#     else
#         puts "Neocities Push failed: #{result[:response].to_s}"
#         session[:error_msg] = "Gallery failed to upload, see logs"
#     end

#     redirect to('/')
# end