#Take home test

A small iOS app that lists the top 20 StackOverflow users and allows you to follow them locally.

## Requirements

- Xcode 26
- iOS 15.0+
- No third-party dependencies

## Architecture

**Pattern:** MVVM with `async/await`, coded to the interface using protocols.

### Why MVVM?

At a base level, its the minimum pattern that cleanly separates view logic from UI, allows testability, and doesnt need a 3rd part
framework. VIPER/Clean would be overkill with no reall benefit for one screen; TCA is a 3rd-party dep (forbidden by brief).

### Why file based persistence?

`UserDefaults` would work, but wouldnt scale properly, however a JSON file in `Documents/` makes storage explicit, and scales if we need to add extra fields later (e.g. followed-at).


### Error handling

- `APIError.offline` — `URLError`
- `APIError.server(statusCode:)`
- `APIError.decoding`
- `APIError.unknown`

Maps to user facing strings in the view model. 
Filebase writes failures are logged but do not surface in-memory state still updates.


## Testing

XCTest

## Out of scope
- Pagination or pull-to-refresh
- User detail screen
- Disk image cache
- SwiftUI
