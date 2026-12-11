require 'date'
require 'themoviedb'
require 'open-uri'
require 'dotenv/load'
require 'pry'

require_relative 'sluggit'

# To use this utility, first you need to get an API Key from
# themoviedb.org. It's free and super duper ding dang simple.
# Copy and paste your key into the TMDB_API_KEY value in the
# .env.example, then remove the .example from the file name
# (DO NOT commit your API key to the repo). When you are ready,
# go to the root directory of this repo and run these command:
#
# $ bundle exec ruby rb/import.rb 12345
# $ bundle exec ruby rb/import.rb 12345 34567
#
# You can run the script with one or many ids, and those are
# found on a single movie page at themoviedb.org. The domain
# looks something like this:
#
# https://www.themoviedb.org/movie/8193-napoleon-dynamite
#
# The id for Napolean Dynamite is right there: 8193. So I copy
# that and then paste it in with the script up above. The script
# then automatically creates the necessary file with the output.
#
# napoleon-dynamite-2004.md

Tmdb::Api.key(ENV['TMDB_API_KEY'])

input_ids = ARGV

if input_ids.empty?
  puts "You must provide at least one movie id (from themoviedb.org), like this:\n\n"
  puts "$ bundle exec ruby tmdb.rb 81933\n\n"
  puts "Or you can provide multiple ids at once, like this:\n\n"
  puts "$ bundle exec ruby tmdb.rb 666 665 664\n\n"
  return
end

puts "\nHere we go to the lovely land of AudioFilms!\n\n"

input_ids.each do |id|
  movie    = Tmdb::Movie.detail(id)
  title    = movie['original_title']
  poster   = movie['poster_path']
  released = movie['release_date']
  slug     = sluggit(title, released)

  # RETURN because the episode has already been imported!
  if File.exist?("_films/#{slug}.md")
    puts "#{title} has already been imported."
    return
  end

  puts "=> Processing files for #{title}..."

  puts "* Creating _film file 👍🏻"
  File.open("_films/#{slug}.md", "w") do |f|
    f.write(
    <<~EOS
    ---
    tmdb-id: #{id}
    layout: film
    added: #{Date.today.strftime("%F")}
    released: #{released}
    slug: #{slug}
    title: >
      #{title}
    description: >
      #{movie['overview']}
    ---
    EOS
    )
  end

  puts "* Saving poster to the Desktop 👍🏻"
  URI.open("https://image.tmdb.org/t/p/w780#{poster}") do |jpg|
    File.open("/Users/eli/Desktop/#{slug}.jpg", 'w+b') do |file|
      file.write(jpg.read)
    end
  end

  puts "SUCCESS - #{title} files were processed!\n\n"
end
