task :build_site do
    puts "Building site..."
    Dir.chdir("site") do
        sh "bundle exec jekyll build"
    end
end

task :serve_site do
    puts "Serving site..."
    Dir.chdir("site") do
        sh "bundle exec jekyll serve"
    end
end

task :push_site do
    puts "Pushing site to Neocities!"
    Dir.chdir("site") do
        sh "bundle exec jekyll build"
        sh "neocities push _out"
    end
end

task :art_uploader do
    puts "Running the art uploader site..."
    Dir.chdir("art_uploader") do
        sh "bundle exec ruby app.rb"
    end
end