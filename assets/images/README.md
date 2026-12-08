# NoteNest image assets

The app renders a local fallback pattern until these optional images are added.
Do not fetch images at runtime.

Use this consistent suffix for each generated image:

> cinematic, dark moody lighting, deep navy-black tones with subtle burnt orange and muted gold highlights, shallow depth of field, photorealistic, no text, no logos, high resolution

- `hero_bg.jpg`: a student studying with a laptop and notebooks in a dim university library at night, warm desk lamp glow, bookshelves softly blurred, portrait composition.
- `auth_bg.jpg`: a grand university building facade at dusk with soft glowing windows, portrait composition.
- `profile_bg.jpg`: a quiet NUML campus or library scene at dusk, with a dark overlay-friendly composition.
- `numl_logo.png`: the official NUML logo with a transparent background. If omitted, the app shows a local NUML monogram.
- `pattern_bg.jpg`: abstract dark academic texture with faint grid lines, equations and geometric shapes, very low contrast.
- `section_bg_1.jpg`: close-up of an open textbook and pen on a dark desk, blurred background.
- `section_bg_2.jpg`: silhouettes of students walking on a campus at blue hour.
- `semester_1.jpg` through `semester_8.jpg`: distinct library aisle, lab, lecture hall, study group, laptop code, and architectural details; keep consistent dark colour grading.

All images are optional local assets. The app never downloads them. If `hero_bg.jpg` or `auth_bg.jpg` is missing, a dark, locally drawn campus-facade-and-books illustration is shown instead of a plain grid.
