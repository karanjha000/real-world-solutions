# VoiceLift — Known Limitations

## Technical Limitations

1. **OCR Engine:** Currently uses Google ML Kit on-device OCR. Complex layouts, handwritten text, and low-resolution images may produce inaccurate results. No cloud OCR fallback in this version.

2. **Authentication:** No user authentication system. All users share anonymous access. User-specific history requires implementation.

3. **Offline Mode:** History stored locally via SharedPreferences. Backend sync requires active internet connection.

4. **Serverpod Codegen:** Endpoints and protocol files are manually written. Full Serverpod CLI code generation (`serverpod generate`) should be run before deployment.

5. **Image Storage:** Images are not persisted to the server. Only extracted text and metadata are stored.

6. **TTS Languages:** TTS availability depends on device language packs. Some languages may not have default TTS voices installed.

7. **Camera Quality:** OCR accuracy depends on image quality. Poor lighting, motion blur, and extreme angles reduce confidence scores.

## Scope Limitations

- No user accounts or profiles
- No social sharing features
- No real-time collaboration
- No barcode/QR code scanning
- No handwriting recognition
- No document format parsing (PDF, DOCX)

## Platform Support

- Android: Full support
- iOS: Supported (requires iOS deployment target 13.0+)
- Web: Partial (camera API varies by browser)
- Desktop: Not supported

## Performance Notes

- On-device OCR is fast but may warm up on first scan
- Large images (>10MB) may cause memory issues on low-end devices
- TTS pauses when app goes to background
