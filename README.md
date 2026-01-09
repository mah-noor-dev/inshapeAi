**InShape AI**

InShape AI is a virtual fitness assistant app built with Flutter & Dart that helps users achieve their fitness goals by providing personalized workout guidance using AI-based body recognition. It goes beyond standard fitness apps by analyzing user movements and giving real-time corrections, just like a personal trainer.

**Features**

Virtual Fitness Guide: Recognizes your body posture and movements to provide accurate guidance.

Personalized Workouts: Custom workout plans based on your fitness level and goals.

Progress Tracking: Monitor your improvements over time.

**Firebase Integration:**

Authentication (Sign Up / Login)

Real-time database for storing user data

Intuitive UI: Clean and easy-to-use interface for seamless interaction.

All-in-One: Works like Samsung Health but with AI-powered personal guidance.

**Tech Stack**

Frontend: Flutter, Dart

Backend / Database: Firebase

Authentication

Firestore / Realtime Database

AI / ML: Body recognition & movement tracking (using ML Kit / TensorFlow Lite or similar)

Other Libraries: Provider / Bloc (state management), animation libraries

**Installation**

Clone the repository:

git clone https://github.com/mah-noor-dev/inshape-ai.git
cd inshape-ai


Install dependencies:

flutter pub get


Run the app on emulator or device:

flutter run


Make sure to set up your Firebase project and replace the configuration files.

**How it Works**

User signs up or logs in via Firebase Authentication.

AI module scans user’s body using the camera.

App generates real-time feedback to correct posture and movement.

User can track workouts, progress, and history through the database.

**Future Improvements**

Add diet and nutrition guidance.

Integrate AI-powered exercise recommendations based on progress.

Add social features to share achievements.

Enhance AI with pose estimation for advanced exercises.

Contributors

Mahnoor – Project Lead, Flutter & AI integration
