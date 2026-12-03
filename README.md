# Happy Birthday, Disha!

A personal, single-page birthday surprise for Disha, also called Sunder. It opens with a wrapped gift, reveals a birthday card, then presents all eight supplied photos in a full-screen story before the closing wish.

## Run locally

From D:\disha, start the local page with:

    python -m http.server 4173 --directory dist

Open http://localhost:4173.

## Supplied photos

The eight original uploads are kept in scripts as Media.jpg and Media (1).jpg through Media (7).jpg. The gallery order is set in dist/app.js. The preparation script creates optimized site copies in dist/assets/photos and crops away phone screenshot controls and letterboxing from the applicable images. Source originals are left unchanged.

To rebuild the optimized photo copies after changing any original:

    powershell -ExecutionPolicy Bypass -File .\scripts\prepare-photos.ps1

The photo focal points, descriptions, and short birthday wishes are in the photos array near the top of dist/app.js. On large screens, photos sit on the right at or below their source size to stay sharp; on phones, portraits fill the screen and the group photo stays fully visible. Slides advance every 4.4 seconds.

## Edit the wording

The title, gift card, and final wish are in dist/index.html. Photo descriptions and wishes are in dist/app.js. The greeting is Happy Birthday, Disha! The card also uses the nickname Sunder.

## Music

The visitor starts the optional background song by opening the gift. The small music icon can mute or resume it. The track is by Serge Quadrado and is licensed under CC BY-NC 4.0, so this version is for personal, non-commercial sharing.

## Deploy to Render

This is a static site. Its files are already built in `dist`; there are no packages to install, server process to start, or environment variables to configure.

1. In Render, choose **New** → **Static Site**, then connect GitHub and select `dipak013/disha_bday`.
2. Set **Name** to `disha-birthday` (choose another available name if Render says it is taken).
3. Set **Branch** to `main`. Leave **Root Directory** blank.
4. Copy the **Build Command** from `render.yaml` at the repository root. It checks that the page, music, and all eight optimized photos are present.
5. Set **Publish Directory** to `dist`. Leave **Environment Variables** empty.
6. Select **Create Static Site** and wait for the first deploy to show **Live**. Open the `onrender.com` URL shown in the service page and check the gift opening, photos, and music.

Render can redeploy automatically when you push later changes to the connected branch. The service name determines the URL, so the exact address depends on availability; Render shows the final URL in the dashboard.

See [Render's static site deployment guide](https://render.com/docs/static-sites).
