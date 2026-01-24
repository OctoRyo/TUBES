# 📘 Tracko - Real-Time Object Tracking System

**Flutter Application + Python YOLO Backend**

A comprehensive real-time object detection and tracking system built with Flutter for the frontend and Python with YOLOv8 for AI-powered backend processing.

---

## System Overview

This project is a **real-time object detection and tracking system** that detects and tracks moving objects such as:

* Person
* Bag / Backpack / Handbag
* Suitcase
* Laptop
* Bottle
* Chair
* And 70+ other COCO dataset objects

### Technologies Used

**Frontend (Flutter)**
- Flutter SDK
- Dart
- camera package (live camera feed)
- http package (API communication)
- provider (state management)
- permission_handler (camera permissions)
- Multi-language support (English, Urdu, Sindhi)

**Backend (Python)**
- Python 3.9+
- YOLOv8 (Ultralytics) - AI object detection
- OpenCV - Image processing
- FastAPI - REST API framework
- PyTorch - Deep learning framework
- NumPy - Numerical computations

---

## Architecture

### Data Flow

1. **Flutter App** captures camera frames every 300ms
2. **Frame Upload** to Python backend via HTTP POST
3. **YOLO Processing** detects and tracks objects
4. **Results Return** with bounding boxes, class names, confidence scores, and tracking IDs
5. **UI Update** displays boxes and labels overlaid on camera feed

### Project Structure

```
tracko/
├── backend/                          # Python YOLO backend
│   ├── main.py                       # FastAPI server
│   ├── requirements.txt              # Python dependencies
│   └── README.md                     # Backend documentation
│
├── lib/
│   ├── main.dart                     # App entry point
│   ├── core/                         # Core app utilities
│   │   ├── constants/
│   │   │   └── app_colors.dart       # Color scheme
│   │   ├── theme/
│   │   │   └── app_theme.dart        # Material theme
│   │   ├── utils/
│   │   │   └── app_localization.dart # i18n support
│   │   └── services/
│   │       └── tracking_api_service.dart # Backend API client
│   │
│   ├── common/                       # Reusable widgets
│   │   └── widgets/
│   │       ├── custom_button.dart
│   │       ├── custom_snackbar.dart
│   │       └── loading_indicator.dart
│   │
│   └── features/
│       └── object_tracking/          # Tracking feature (MVC)
│           ├── models/
│           │   └── detection_model.dart
│           ├── controllers/
│           │   └── tracking_controller.dart
│           ├── screens/
│           │   └── object_tracking_screen.dart
│           └── widgets/
│               ├── camera_preview_widget.dart
│               ├── detection_overlay_widget.dart
│               └── tracking_info_widget.dart
│
└── assets/
    └── translations/                 # Localization files
        ├── en-US.json                # English
        ├── ur-PK.json                # Urdu
        └── sd-PK.json                # Sindhi
```

---

## Setup Instructions

### Backend Setup

1. **Navigate to backend directory**
   ```bash
   cd backend
   ```

2. **Install Python dependencies**
   ```bash
   pip install -r requirements.txt
   ```

3. **Start the server**
   ```bash
   uvicorn main:app --host 0.0.0.0 --port 8000 --reload
   ```

4. **Verify server is running**
   - Open browser: `http://127.0.0.1:8000/docs`
   - You should see FastAPI Swagger UI

### Flutter App Setup

1. **Get dependencies**
   ```bash
   flutter pub get
   ```

2. **Run the app**
   ```bash
   flutter run
   ```

3. **Grant camera permission** when prompted

4. **Start tracking** by tapping the "Start Tracking" button

---

## Features

### ✅ Real-Time Object Detection
- Live camera feed processing
- Detection updates every 300ms
- Low latency (~30-50ms per frame)

### ✅ Object Tracking
- Unique tracking ID for each object
- Persistent IDs across frames
- Track multiple objects simultaneously

### ✅ Multi-Language Support
- English (en-US)
- Urdu (ur-PK)
- Sindhi (sd-PK)

### ✅ Visual Feedback
- Color-coded bounding boxes
  - Green for Person
  - Orange for Bags
  - Blue for other objects
- Confidence percentage display
- Tracking ID labels
- Connection status indicator

### ✅ Clean Architecture
- MVC pattern
- Separation of concerns
- Reusable widgets
- Centralized theme and colors
- Error handling
- Loading states

---

## API Endpoints

### GET `/`
Health check and server status

**Response:**
```json
{
  "status": "running",
  "message": "Real-Time Object Tracking API",
  "model_loaded": true
}
```

### POST `/track`
Upload frame for object detection

**Request:** Multipart form data with image file

**Response:**
```json
{
  "success": true,
  "count": 2,
  "objects": [
    {
      "class_id": 0,
      "class_name": "person",
      "confidence": 0.89,
      "track_id": 1,
      "bounding_box": {
        "x1": 100.5,
        "y1": 50.2,
        "x2": 200.3,
        "y2": 300.8
      }
    }
  ],
  "image_shape": {
    "height": 720,
    "width": 1280
  }
}
```

### GET `/health`
Server health check

---

## Performance

- **Model**: YOLOv8 Nano (optimized for speed)
- **FPS**: 30+ on CPU, 100+ on GPU
- **Latency**: ~30-50ms per frame
- **Frame Rate**: 3-4 FPS (300ms interval)
- **Accuracy**: 85%+ for common objects

---

## Use Cases

- 🏫 Campus security and monitoring
- 👥 Crowd counting and analysis
- 🎒 Bag detection for security
- 📊 Movement pattern analysis
- 🔬 University final-year project
- 🏢 Smart surveillance systems

---

## Project Highlights

### Following Best Practices
✅ Clean code architecture  
✅ MVC design pattern  
✅ Reusable components  
✅ Proper error handling  
✅ Loading states  
✅ Localization support  
✅ Consistent theming  
✅ Type safety  
✅ Documentation  

### Responsive Design
- Adapts to different screen sizes
- Proper aspect ratio handling
- Touch-friendly UI controls

### Performance Optimizations
- Frame throttling (300ms)
- Efficient API calls
- Minimal state updates
- Async operations
- Proper resource cleanup

---

## Troubleshooting

### Backend Issues

**Problem:** Model not loading  
**Solution:** Manually download YOLOv8 model
```bash
yolo download model=yolov8n.pt
```

**Problem:** Port already in use  
**Solution:** Change port number
```bash
uvicorn main:app --host 0.0.0.0 --port 8001
```

### Flutter Issues

**Problem:** Camera permission denied  
**Solution:** Grant camera permission in device settings

**Problem:** Cannot connect to backend  
**Solution:** Ensure backend server is running on `http://127.0.0.1:8000`

**Problem:** Dependencies not installing  
**Solution:** Run `flutter pub get` and check Flutter version

---

## For Viva / Presentation

### One-Line Summary
> "Our Flutter application captures real-time video frames and sends them to a Python-based YOLOv8 backend using FastAPI, which performs AI-powered object detection and tracking, and returns annotated results to the app with bounding boxes and tracking IDs."

### Key Points to Highlight
1. **Modern Tech Stack**: Flutter + Python + AI (YOLO)
2. **Real-Time Processing**: Live camera with 300ms update interval
3. **Multi-Language**: English, Urdu, Sindhi support
4. **Clean Architecture**: MVC pattern, separation of concerns
5. **Scalable**: Easy to add more object types
6. **Practical**: Real-world security and monitoring applications

---

## Future Enhancements

- [ ] Video recording with annotations
- [ ] Object trajectory visualization
- [ ] Alert notifications for specific objects
- [ ] Cloud deployment
- [ ] Database integration for tracking history
- [ ] Multi-camera support
- [ ] Advanced analytics dashboard

---

**Built with ❤️ for real-time object tracking**
