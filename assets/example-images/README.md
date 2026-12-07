# Example device photos

Photos for testing the app we build during the course: an employee uploads a photo of the equipment, and the model assesses its condition and helps decide on a return or a warranty claim.

| File | Format | Dimensions | Size |
| --- | --- | --- | --- |
| `laptop-1.png` | JPEG despite the `.png` extension | 3024 x 3135 | 1.2 MB |
| `laptop-2.webp` | WebP | 863 x 843 | 166 KB |
| `phone-1.jpg` | JPEG | 900 x 1200 | 107 KB |
| `phone-2.jpeg` | JPEG | 387 x 516 | 15 KB |
| `phone-3.jpeg` | JPEG | 449 x 445 | 32 KB |

The set is deliberately varied, like the files customers actually send in: different formats, very large and very small photos, an extension that does not match the content.

## How to use them

- In E2E tests, upload these files through the application's real form (Playwright `setInputFiles`).
- In a manual check of the application, upload each photo and read the model's assessment.
- Point to this directory in the root `AGENTS.md` so the agent uses these files.

## Rules

- Do not rename the files and do not add the device condition to their names. The name says only whether it is a laptop or a phone.
- Do not crop the photos, change their format, or add labels or captions on them.
- Never tell the model what is in the photo, neither in the prompt nor in test data. The model has to assess it on its own, just like with a customer's photo.
- The case description the employee types into the form is separate data. Do not mix it with what is visible in the photo.
- The test checks the model's actual assessment. Do not assume up front what the model should see.
- For upload tests, do not generate your own images, illustrations or empty files. Use only real photos.
