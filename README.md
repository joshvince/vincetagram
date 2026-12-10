# Vincetagram
Vincetagram is a private, image-based social network designed for me and my family to store and share images with people we know. The app is also sometimes known as "Postcard".

The app has very basic image sharing functionality - admin users can upload posts containing images or videos, these posts can be viewed in a feed (if you have been invited) or using a direct link to the post.

Auth happens by a magic email link, there are no passwords at all. Admin users are the only users who can invite someone, and then that person will receive an email to sign in, with a link and a code they can type in instead. If they get logged out, they can generate another link again. Admins can also create a sign-in link for someone from the Users page and send it to them directly. Links are single use and last an hour.

The emails are sent via Amazon SES. Credentials are included on the production box.

# Development
This is a rails app. You need to have Ruby and PSQL installed locally for it to work. Check the `.ruby-version` file for specific version information.

Although we run the production application in docker, I haven't set up the development environment to run in docker.

## Setup
- Check out `.env.example` for the variables you'll need in your environment. `DATABASE_URL`, `FILE_STORAGE_ROOT` and `BLOB_STORAGE_ROOT` are for production only
- `bin/bundle install` to install deps
- `bin/rake db:prepare` to create and migrate the database
- `bin/dev` to start the application on port 3000

Development and test never touch production data, even if `.env` holds the production values docker-compose uses. They use the local databases in `config/database.yml` whatever `DATABASE_URL` holds, store blobs in `storage/` rather than `BLOB_STORAGE_ROOT`, and copy uploads to `storage/archive` (`tmp/storage/archive` in test) rather than `FILE_STORAGE_ROOT`.

# Production
This is currently deployed on my home server using docker. You can see pretty much exactly how this works in the Dockerfile and docker-compose.yml files. Essentially, we manage the environment from an .env file on the box, using docker to expose volumes to interact with the database and the wider server (as assets are copied from our application to the archive containing my media.)

To see more, you'd have to visit my [config repo](https://github.com/joshvince/vince-family-archive-config) which is private.

## Images and Videos
When images are uploaded, the Rails server stores them as an ActiveStorage blob.

These blobs are stored in a volume which is defined in the BLOB_STORAGE_ROOT environment variable drawn from the .env file on the outer system which will run docker. The docker-compose.yml file binds the directory (in the container) in the variable to a volume in the server (outside of the container).

This means that blobs will be stored outside the server, and therefore will not be wiped with each deploy. Only production reads BLOB_STORAGE_ROOT. Development stores blobs in the gitignored `storage/` directory.

### Display copy
The original upload is kept untouched. The feed and post pages show one copy, 1440px wide and saved as WebP, generated in the background after upload. It is usually 100 to 250KB, a few percent of the original. When a photo is analysed, `TintedImageAnalyzer` records its width, height and average colour, which the feed uses for the photo's shape and the tint behind its caption.

Photos uploaded before this existed have none of that. Run `bin/rails posts:process_photos` once on the server to record it and generate their copies.

### Syncing the images to the archive
Images themselves are sync'd when they are saved from the blob directory to the main archive on the server. The archive is where I store all of our important documents and media. Vincetagram is the main way we add new media files to the archive.

The docker-compose.yml file binds the directory (in the container) in the FILE_STORAGE_ROOT environment variable to a volume in the server (outside of the container). This is where the big archive of photos is.

When a post is created, the media file associated is automatically synced into the archive - it's also stored in the rails ActiveStorage location, meaning eventually I will run out of space...

Inside `Post.rb` there's a method to sync the uploaded image to the directory. It builds a directory based on today's date and then writes to a file in the volume (which is outside the docker container).

The Rails app does not destroy or change anything in that directory, it only writes to it.
The Rails app runs using the `rails` user, which has been given write permissions on the outer directory manually from inside the server.

# Deploying
Run `bin/deploy` from the Mac. It SSHes into vince-archive, pulls main in `~/postcard` (where this repo lives on the box), then runs `docker compose build && docker compose up -d`.

For more detailed deployment information, check out the guide in the server config [repo](https://github.com/joshvince/vince-family-archive-config)

# Congratulations
You made it to the end. Here's a picture of the app

<img src="screenshot.png" width="200" height="auto">
