#!/bin/bash
# Quick setup script for the Blog API tutorial

echo "==> Creating virtual environment..."
/usr/local/bin/python3.13 -m venv venv

echo "==> Activating virtual environment..."
source venv/bin/activate

echo "==> Installing dependencies..."
pip install -r requirements.txt

echo "==> Running database migrations..."
python manage.py makemigrations posts
python manage.py migrate

echo ""
echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "  1. source venv/bin/activate"
echo "  2. python manage.py createsuperuser"
echo "  3. python manage.py runserver"
echo "  4. Open http://127.0.0.1:8000/api/posts/"
