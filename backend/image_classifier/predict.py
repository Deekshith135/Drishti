import torch
from torchvision import transforms, models
from PIL import Image
import os
import shutil

# -------------------------------
# Step 1: Load the trained model
# -------------------------------
model = models.resnet18(weights=None)
model.fc = torch.nn.Linear(model.fc.in_features, 2)  # must match training setup
import os
model_path = os.path.join(os.path.dirname(__file__), "models", "healthy_unhealthy_model.pth")
model.load_state_dict(torch.load(model_path, map_location=torch.device('cpu')))
model.eval()

# -------------------------------
# Step 2: Transformations (match training)
# -------------------------------
transform = transforms.Compose([
    transforms.Resize((224, 224)),  # same size as training
    transforms.ToTensor(),
    transforms.Normalize([0.485, 0.456, 0.406],
                         [0.229, 0.224, 0.225])
])

# -------------------------------
# Step 3: Prediction function
# -------------------------------
def predict_image(image_path):
    image = Image.open(image_path).convert('RGB')
    img_tensor = transform(image).unsqueeze(0)

    with torch.no_grad():
        output = model(img_tensor)
        _, predicted = torch.max(output, 1)

    classes = ["Healthy", "Unhealthy"]
    return classes[predicted.item()]

# This section is now handled by the FastAPI server
if __name__ == "__main__":
    print("This module is now used through the FastAPI server")
