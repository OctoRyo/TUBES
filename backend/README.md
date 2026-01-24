# Real-Time Object Tracking Backend

Python FastAPI backend with YOLOv8 for real-time object detection and tracking.

## Setup Instructions

### 1. Install Python Dependencies

```bash
cd backend
pip install -r requirements.txt
```

### 2. Download YOLO Model

The YOLOv8 nano model will be downloaded automatically on first run. Alternatively, you can download it manually:

```bash
yolo download model=yolov8n.pt
```

### 3. Run the Server

```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

The server will start at: `http://127.0.0.1:8000`

## API Endpoints

### GET `/`
Health check and status

**Response:**
```json
{
  "status": "running",
  "message": "Real-Time Object Tracking API",
  "model_loaded": true
}
```

### POST `/track`
Upload image frame for object detection and tracking

**Request:**
- Multipart form data with image file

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

## Testing

### Using Swagger UI

Navigate to `http://127.0.0.1:8000/docs` to access interactive API documentation.

### Using cURL

```bash
curl -X POST "http://127.0.0.1:8000/track" \
  -H "accept: application/json" \
  -H "Content-Type: multipart/form-data" \
  -F "file=@test_image.jpg"
```

## Supported Objects

The YOLOv8 model can detect 80 COCO classes including:
- Person
- Backpack
- Handbag
- Suitcase
- Laptop
- Bottle
- Chair
- And many more...

## Performance

- **Model**: YOLOv8 Nano (fastest)
- **FPS**: 30+ on CPU, 100+ on GPU
- **Latency**: ~30-50ms per frame on CPU

## Troubleshooting

### Model Download Failed
If the model doesn't download automatically, manually download it:
```bash
wget https://github.com/ultralytics/assets/releases/download/v0.0.0/yolov8n.pt
```

### Port Already in Use
Change the port number:
```bash
uvicorn main:app --host 0.0.0.0 --port 8001
```

### GPU Support
For GPU acceleration, install PyTorch with CUDA support:
```bash
pip install torch torchvision --index-url https://download.pytorch.org/whl/cu118
```
