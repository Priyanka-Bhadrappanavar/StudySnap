# StudySnap

An iOS app that turns your handwritten notes, textbooks, and PDFs into AI-generated flashcard decks — so you can study smarter, not harder.

---

## Features

- **Camera capture** — photograph notes or textbook pages directly from the app
- **PDF import** — pick any PDF from your device and extract its text
- **On-device OCR** — Apple's Vision framework reads text from images with no internet required
- **AI flashcard generation** — sends extracted text to OpenAI GPT-4o-mini and returns question/answer pairs based strictly on your content
- **Review & curate** — preview AI-generated cards, select or deselect individual ones before saving
- **Deck management** — create, rename, delete, and search decks
- **Flashcard editor** — add, edit, or delete individual cards manually
- **Study mode** — flip through cards, mark each as "Got It" or "Still Learning" to track mastery
- **Quiz mode** — multiple-choice quiz auto-generated from your deck with live score tracking
- **Progress tracking** — per-card mastery state persisted across sessions via Core Data

---

## Tech Stack

| Layer | Technology |
|---|---|
| Language | Swift 5 |
| UI | UIKit (Storyboard + programmatic) |
| OCR | Apple Vision framework (`VNRecognizeTextRequest`) |
| PDF parsing | Apple PDFKit |
| AI generation | OpenAI Chat Completions API (`gpt-4o-mini`) |
| Persistence | Core Data |
| Minimum iOS | iOS 16+ |

No third-party dependencies or package manager required — all frameworks are part of the Apple SDK.

---

## Requirements

- **Xcode 16** or later
- **iOS 16.0+** device or simulator
- An **OpenAI API key** with access to `gpt-4o-mini`
- A Mac running macOS Sonoma or later (for Xcode 16)

---

## Setup & Installation

### 1. Clone the repository

```bash
git clone https://github.com/<your-username>/StudySnap.git
cd StudySnap
```

### 2. Open the Xcode project

```bash
open "StudySnap/StudySnap.xcodeproj"
```

### 3. Configure your OpenAI API key

> **Security warning:** Never commit a real API key to a public repository.

Open `StudySnap/Info.plist` and replace the placeholder value for `OPENAI_API_KEY`:

```xml
<key>OPENAI_API_KEY</key>
<string>YOUR_API_KEY_HERE</string>
```

To get an API key:
1. Go to [platform.openai.com](https://platform.openai.com)
2. Create an account and navigate to **API Keys**
3. Generate a new secret key and paste it into `Info.plist`

> **Recommended:** For production use, store the key in an `.xcconfig` file that is listed in `.gitignore` rather than directly in `Info.plist`.

### 4. Set your development team

In Xcode:
1. Select the `StudySnap` project in the navigator
2. Go to **Signing & Capabilities**
3. Under **Team**, select your Apple Developer account

### 5. Build & run

Select a simulator or a connected device and press **Cmd + R**.

---

## Project Structure

```
StudySnap/
├── Controllers/
│   ├── HomeTableViewController.swift      # Deck list (root screen)
│   ├── FlashcardListViewController.swift  # Cards inside a deck
│   ├── FlashcardEditViewController.swift  # Add / edit a card
│   ├── CameraViewController.swift         # Camera capture + photo library picker
│   ├── AIPreviewTableViewController.swift # Review AI-generated cards before saving
│   ├── StudyViewController.swift          # Flip-card study session
│   ├── QuizViewController.swift           # Multiple-choice quiz
│   ├── DeckTableViewCell.swift            # Custom deck list cell
│   ├── FlashcardTableViewCell.swift       # Custom flashcard list cell
│   └── ImageThumbnailCell.swift           # Image preview cell
├── Services/
│   ├── OCRService.swift                   # Vision-based text extraction from images
│   ├── PDFService.swift                   # PDFKit-based text extraction from PDFs
│   ├── OpenAIService.swift                # OpenAI API client for flashcard generation
│   └── CoreDataService.swift             # CRUD layer over Core Data
├── Models/
│   └── StudySnap.xcdatamodeld             # Core Data model (Deck, Flashcard entities)
└── Supporting/
    ├── AppDelegate.swift
    ├── SceneDelegate.swift
    └── Info.plist                         # App config + API key slot
```

---

## How It Works

```
[Camera / PDF Import]
        │
        ▼
[OCR / PDFKit extracts text]
        │
        ▼
[OpenAI GPT-4o-mini generates Q&A pairs]
        │
        ▼
[User reviews & selects cards]
        │
        ▼
[Core Data saves deck + flashcards]
        │
        ├──▶ Study Mode  (flip cards, mark mastery)
        └──▶ Quiz Mode   (4-option MCQ, scored)
```

---

## Privacy Permissions

The app requests the following permissions at runtime:

| Permission | Reason |
|---|---|
| Camera | Photograph notes and textbook pages |
| Photo Library | Import existing images of notes |

These are declared in `Info.plist` under `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription`.

---

## Known Limitations

- Flashcard generation is capped at ~4,000 characters of input text per request to stay within token limits
- PDF extraction is capped at 20,000 characters across all pages
- Quiz mode requires a minimum of 4 flashcards in a deck (to populate 4 answer choices)
- Mastery state resets if you delete and recreate a deck

---

## Author

**Priyanka Bhadrappanavar**  
MS Information Systems — Northeastern University  
Course: Smartphone-based Development (Spring 2026)
