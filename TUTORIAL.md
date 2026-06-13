# Django + DRF Tutorial: Build a Blog API from Scratch

> **Who is this for?** Junior Python/JavaScript developers who want to build real REST APIs with Django.
> **What you'll build:** A fully working Blog API — posts, comments, users, authentication.
> **How this tutorial works:** Every piece of code is explained line by line. You'll never see a block of code and wonder "but WHY?"

---

## Table of Contents

1. [What is Django?](#1-what-is-django)
2. [What is DRF?](#2-what-is-drf)
3. [Project Setup](#3-project-setup)
4. [Your First Django App](#4-your-first-django-app)
5. [Models — Your Database Tables](#5-models)
6. [ORM — Talk to the Database in Python](#6-orm)
7. [Admin Panel — Free Power Tool](#7-admin-panel)
8. [Serializers — The JSON Translator](#8-serializers)
9. [Views — Handle HTTP Requests](#9-views)
10. [URLs — Route Traffic to Views](#10-urls)
11. [Authentication — Who Are You?](#11-authentication)
12. [Permissions — What Can You Do?](#12-permissions)
13. [Testing Your API](#13-testing)
14. [Cheatsheet](#14-cheatsheet)

---

## 1. What is Django?

Imagine you want to build a website that stores blog posts in a database and returns them as JSON. Without a framework you'd have to:

- Write code to connect to the database
- Write raw SQL queries to read/write data
- Parse incoming HTTP requests manually
- Validate data from users
- Handle user login and passwords
- Map URLs like `/posts/` to the right function

**Django does all of that for you.** It's a framework — a pre-built structure you drop your code into, rather than building the scaffolding yourself.

Here's the big picture of how a Django app handles a request:

```
User's browser or app
        │
        │  GET /api/posts/
        ▼
   URL Router              ← "Which view handles /posts/?"
        │
        ▼
   View (your logic)       ← "Fetch the posts, prepare a response"
        │
        ▼
   Model / Database        ← "SELECT * FROM posts"
        │
        ▼
   View again              ← "Turn the data into JSON"
        │
        ▼
   Response: [{"title": "Hello"}, ...]
```

> **If you know JavaScript:** Django is like Express.js but with built-in database tools, user auth, an admin panel, and a lot more — all configured and ready to go. You'd need 10+ npm packages to replicate what Django gives you out of the box.

---

## 2. What is DRF?

**Django REST Framework (DRF)** is a toolkit that sits on top of Django and makes building REST APIs much easier.

Django alone is great for building websites that return HTML. DRF adds the tools you need to build APIs that return JSON:

```
Django alone:   great for HTML websites
Django + DRF:   great for JSON APIs (what mobile apps and React frontends consume)
```

Here's what DRF gives you on top of Django:

| DRF Feature | What it does | Without it, you'd have to... |
|---|---|---|
| Serializers | Convert Python objects → JSON | Manually write `json.dumps()` for every model |
| ViewSets | Auto-handle GET/POST/PUT/DELETE | Write each method from scratch |
| Authentication | Check tokens/sessions | Write the auth logic yourself |
| Permissions | "Only authors can edit" | Write `if request.user == post.author` everywhere |
| Browsable API | Test your API in a web browser | Use curl or Postman for everything |

---

## 3. Project Setup

### Step 1 — Create a virtual environment

A **virtual environment** is an isolated box for your project's Python packages. It means your blog project uses Django 4.2, and another project on the same computer can use Django 3.2, and they don't conflict.

```bash
# Create the virtual environment (only do this once per project)
python -m venv venv
```

Now activate it — this tells your terminal "use the packages inside this box":

```bash
source venv/bin/activate      # Mac / Linux
venv\Scripts\activate         # Windows
```

You'll know it worked because your terminal prompt changes to show `(venv)` at the start.

### Step 2 — Install Django and DRF

```bash
pip install django djangorestframework
```

- `django` — the main framework
- `djangorestframework` — the DRF add-on

### Step 3 — Create a Django project

```bash
django-admin startproject blog_api
cd blog_api
```

`django-admin startproject` generates the skeleton of your project. Think of it like `npm init` but it also creates the folder structure for you.

After running this, your folder looks like:

```
blog_api/
├── blog_api/               ← A Python package with project-wide config
│   ├── __init__.py         ← Marks this folder as a Python package (leave it empty)
│   ├── settings.py         ← All your configuration lives here
│   ├── urls.py             ← The "main switchboard" — routes URLs to apps
│   └── wsgi.py             ← Used when deploying to a production server
└── manage.py               ← Your Swiss Army knife command-line tool
```

The most important file right now is `settings.py`. Open it and take a look — it controls everything from your database connection to which apps are installed.

### Step 4 — Tell Django about DRF and your app

Open `blog_api/settings.py`. Find the `INSTALLED_APPS` list and add two entries:

```python
INSTALLED_APPS = [
    'django.contrib.admin',          # The admin panel at /admin/
    'django.contrib.auth',           # Built-in user login/logout system
    'django.contrib.contenttypes',   # Internal Django machinery
    'django.contrib.sessions',       # Session support
    'django.contrib.messages',       # Flash messages (like "Post saved!")
    'django.contrib.staticfiles',    # CSS/JS file serving
    'rest_framework',                # ← ADD: enables DRF across the project
    'rest_framework.authtoken',      # ← ADD: enables token-based authentication
    'posts',                         # ← ADD: your app (we'll create it next)
]
```

**Why do we need to register apps?** Django won't touch a package unless it's listed here. Think of it as an opt-in system — nothing runs unless you explicitly say "yes, include this."

Then scroll to the bottom of `settings.py` and add this DRF configuration block:

```python
REST_FRAMEWORK = {
    # How Django figures out WHO is making the request
    'DEFAULT_AUTHENTICATION_CLASSES': [
        'rest_framework.authentication.TokenAuthentication',
        'rest_framework.authentication.SessionAuthentication',
    ],
    # What logged-in status is required by default
    'DEFAULT_PERMISSION_CLASSES': [
        'rest_framework.permissions.IsAuthenticatedOrReadOnly',
    ],
}
```

**What does `IsAuthenticatedOrReadOnly` mean?**
- Anyone (even strangers) can make GET requests to read data
- Only logged-in users can POST, PUT, or DELETE

### Step 5 — Start the development server

```bash
python manage.py runserver
```

Open http://127.0.0.1:8000 in your browser. You should see Django's welcome page. That means it's working.

To stop the server: press `Ctrl + C`.

---

## 4. Your First Django App

Django projects are divided into **apps**. An app is a self-contained module focused on one part of your project.

For example:
- `posts` app — handles blog posts and comments
- `users` app — handles user profiles
- `notifications` app — handles email notifications

This separation keeps your code organized as the project grows. Today we'll create just one app: `posts`.

```bash
python manage.py startapp posts
```

This generates a new folder:

```
posts/
├── __init__.py       ← Marks this as a Python package
├── admin.py          ← Register models to appear in the admin panel
├── apps.py           ← App configuration (rarely need to touch this)
├── models.py         ← Define your database tables here
├── tests.py          ← Write automated tests here
└── views.py          ← Handle HTTP requests here
```

You'll also need to create two files yourself:
- `posts/serializers.py` — translates between Python objects and JSON
- `posts/urls.py` — defines the URL routes for this app

---

## 5. Models

A **model** is a Python class that represents a table in your database.

Each class = one table. Each attribute on the class = one column in that table.

Here's the simplest possible model to understand the idea:

```python
class Post(models.Model):
    title = models.CharField(max_length=200)
```

This tells Django: "Create a table called `posts_post` with a column called `title` that holds text up to 200 characters."

Now let's write the real thing. Open `posts/models.py` and replace everything with:

```python
from django.db import models
from django.contrib.auth.models import User
#
# models      — gives us the Model base class and all field types
# User        — Django's built-in user model (has username, email, password already)
```

Now define the Post model:

```python
class Post(models.Model):
    title   = models.CharField(max_length=200)
    # CharField = short text. max_length is required.

    content = models.TextField()
    # TextField = long text. No length limit.

    author  = models.ForeignKey(User, on_delete=models.CASCADE, related_name='posts')
    # ForeignKey = a link to another table (one User → many Posts)
    # on_delete=CASCADE means: if the user is deleted, delete their posts too
    # related_name='posts' lets us do user.posts.all() later

    created = models.DateTimeField(auto_now_add=True)
    # auto_now_add=True means: set this timestamp automatically when the post is CREATED
    # You never set it manually — Django handles it

    updated = models.DateTimeField(auto_now=True)
    # auto_now=True means: update this timestamp every time the post is SAVED

    def __str__(self):
        return self.title
    # This controls what shows up in the admin panel and in the shell
    # Without it you'd see "Post object (1)" instead of the actual title

    class Meta:
        ordering = ['-created']
    # The '-' means descending — so newest posts come first by default
```

Now define the Comment model:

```python
class Comment(models.Model):
    post    = models.ForeignKey(Post, on_delete=models.CASCADE, related_name='comments')
    # Each comment belongs to one Post
    # related_name='comments' lets us do post.comments.all() later

    author  = models.ForeignKey(User, on_delete=models.CASCADE, related_name='comments')
    # Each comment was written by one User

    text    = models.TextField()
    # The comment body

    created = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Comment by {self.author.username} on '{self.post.title}'"
```

### Apply your models to the database

Writing the model class doesn't automatically create the database table. You need to run two commands:

```bash
# Step 1: Django reads your models and generates a migration file
# A migration file is just instructions for how to change the database
python manage.py makemigrations
```

You'll see output like:
```
Migrations for 'posts':
  posts/migrations/0001_initial.py
    - Create model Post
    - Create model Comment
```

```bash
# Step 2: Django executes those instructions against the actual database
python manage.py migrate
```

You'll see each migration being applied:
```
Applying posts.0001_initial... OK
```

> **The golden rule:** Every time you change a model (add a field, rename one, delete one), you must run `makemigrations` then `migrate` again. Django tracks every change in migration files so the database always stays in sync.

---

## 6. ORM

**ORM** stands for *Object-Relational Mapper*. It's the system that lets you query your database using Python instead of raw SQL.

Here's the same operation in SQL vs the Django ORM:

```
SQL:   SELECT * FROM posts_post WHERE author_id = 3
ORM:   Post.objects.filter(author_id=3)

SQL:   INSERT INTO posts_post (title, content) VALUES ('Hello', 'World')
ORM:   Post.objects.create(title='Hello', content='World')

SQL:   DELETE FROM posts_post WHERE id = 5
ORM:   Post.objects.filter(id=5).delete()
```

The ORM is safer (protects against SQL injection), more readable, and works across different databases — the same code runs on SQLite during development and PostgreSQL in production.

### Try it live — open the Django shell

The Django shell is an interactive Python prompt that has all your models already loaded. It's the best place to experiment.

```bash
python manage.py shell
```

You'll see `>>>`. Now you can run Python code live against your real database.

---

### 6.1 The QuerySet — what the ORM returns

Almost every ORM call returns a **QuerySet**. Think of it as a smart, lazy list.

"Lazy" means: Django builds the SQL query, but doesn't actually run it against the database until you do something with the results (loop over them, convert them to a list, etc.).

```python
# This line does NOT touch the database yet
qs = Post.objects.all()

# The database is queried HERE — when you actually use the result
for post in qs:
    print(post.title)
```

Why lazy? **Performance.** If you build a query in multiple steps (filter, then order, then slice), Django waits until the last moment and runs just ONE optimized SQL query instead of several.

---

### 6.2 Reading Records

Try each of these in the Django shell after creating a few posts in the admin panel.

**Get everything:**

```python
from posts.models import Post

all_posts = Post.objects.all()
# Returns ALL posts. Like SELECT * FROM posts_post
# It's a QuerySet — you can loop over it

for post in all_posts:
    print(post.title)
```

**Get one specific record:**

```python
# Get by primary key (id). Raises Post.DoesNotExist if not found.
post = Post.objects.get(pk=1)
print(post.title)      # "My First Post"
print(post.author)     # <User: alice>
print(post.created)    # 2024-01-15 10:30:00+00:00

# pk means "primary key" — same as id for most models
# You can also write: Post.objects.get(id=1)
```

**What if you're not sure the record exists?**

```python
# .get() raises an error if the record doesn't exist
# .filter().first() returns None instead — much safer
post = Post.objects.filter(id=999).first()
print(post)    # None — no crash!
```

**Count records:**

```python
total = Post.objects.count()
print(f"There are {total} posts")
# Runs: SELECT COUNT(*) FROM posts_post — very fast
```

**Check if anything exists:**

```python
has_posts = Post.objects.filter(author__username="alice").exists()
# Returns True or False
# More efficient than .count() > 0 — stops as soon as it finds one match
```

---

### 6.3 Filtering

`.filter()` is the WHERE clause. You pass conditions as keyword arguments.

The pattern is: `fieldname__lookup=value`

The double underscore `__` separates the field name from the lookup type.

**Exact match (default):**

```python
# These two are identical
Post.objects.filter(title="Hello World")
Post.objects.filter(title__exact="Hello World")
```

**Case-insensitive match:**

```python
Post.objects.filter(title__iexact="hello world")
# Matches "Hello World", "HELLO WORLD", "hello world" — all the same
```

**Contains (like SQL LIKE '%word%'):**

```python
Post.objects.filter(content__contains="django")
# Case-SENSITIVE — only matches "django", not "Django"

Post.objects.filter(content__icontains="django")
# Case-INSENSITIVE — matches "django", "Django", "DJANGO"
```

**Starts or ends with:**

```python
Post.objects.filter(title__startswith="How to")
# Matches "How to build an API", "How to cook pasta", etc.

Post.objects.filter(title__endswith="?")
# Matches every post whose title ends with a question mark
```

**Greater than / less than (for numbers and dates):**

```python
from django.utils import timezone

Post.objects.filter(created__year=2024)
# All posts created in the year 2024

Post.objects.filter(created__gte=timezone.now())
# gte = "greater than or equal to" — posts created from now onwards
# lte = "less than or equal to"
# gt  = "greater than" (strictly)
# lt  = "less than" (strictly)
```

**Filter across a relationship (follow the FK with __):**

```python
# Get posts written by "alice" — this crosses from Post into User
Post.objects.filter(author__username="alice")
# Django joins posts_post to auth_user automatically

# You can go as deep as you need
Post.objects.filter(author__email__icontains="gmail.com")
# Posts written by anyone with a Gmail address
```

**Multiple conditions at once (AND):**

```python
Post.objects.filter(
    author__username="alice",
    title__icontains="django"
)
# Both conditions must be true
# SQL: WHERE author.username = 'alice' AND title LIKE '%django%'
```

---

### 6.4 Excluding Records

`.exclude()` is the opposite of `.filter()` — it's WHERE NOT.

```python
# All posts NOT written by alice
Post.objects.exclude(author__username="alice")

# All posts that don't have "draft" in the title
Post.objects.exclude(title__icontains="draft")

# You can chain filter and exclude together
Post.objects.filter(author__username="alice").exclude(title__icontains="draft")
# Alice's posts, but not her drafts
```

---

### 6.5 Ordering Results

```python
# Oldest first (ascending)
Post.objects.order_by('created')

# Newest first (descending) — the '-' flips the direction
Post.objects.order_by('-created')

# Order by two fields — first by author name, then by date within each author
Post.objects.order_by('author__username', '-created')
```

---

### 6.6 Slicing (Limit and Offset)

QuerySets support Python list slicing. This maps to SQL LIMIT and OFFSET.

```python
Post.objects.all()[:5]       # First 5 posts     → LIMIT 5
Post.objects.all()[5:10]     # Posts 6 through 10 → LIMIT 5 OFFSET 5

Post.objects.all().first()   # The very first result (or None if empty)
Post.objects.all().last()    # The very last result (or None if empty)
```

> **Watch out:** You cannot use negative indexes like `[-1]`. Use `.last()` instead.

---

### 6.7 Creating Records

**Method 1 — `.create()` — one line, immediate save:**

```python
from django.contrib.auth.models import User
from posts.models import Post

alice = User.objects.get(username="alice")

post = Post.objects.create(
    title="My ORM Post",
    content="I created this without touching SQL!",
    author=alice,
)
# After this line, the post exists in the database
print(post.id)    # Django auto-assigned an id, e.g. 3
```

**Method 2 — `.save()` — useful when you want to modify before saving:**

```python
post = Post(title="Draft", content="...", author=alice)
# At this point, the post is NOT in the database yet

post.title = "Final Title"   # Change your mind? No problem.
post.save()                  # NOW it goes into the database
print(post.id)               # Now it has an id
```

---

### 6.8 Updating Records

**Update a single record:**

```python
post = Post.objects.get(id=1)
post.title = "Updated Title"
post.save()
# This runs: UPDATE posts_post SET title='Updated Title' WHERE id=1
```

**Update many records at once — much more efficient:**

```python
# Update every post by alice in ONE SQL query
Post.objects.filter(author__username="alice").update(content="Updated!")

# Without .update() you'd have to loop and call .save() on each one
# That would be N separate SQL queries — slow for large datasets
```

---

### 6.9 Deleting Records

```python
# Delete one record
post = Post.objects.get(id=1)
post.delete()

# Delete many records at once
Post.objects.filter(author__username="spammer").delete()
# Returns: (3, {'posts.Post': 2, 'posts.Comment': 1}) — counts of what was deleted
```

> **Be careful:** Django will also delete any related records that have `on_delete=CASCADE`. Deleting a Post will also delete all its Comments.

---

### 6.10 Querying Relationships

This is where the ORM gets really powerful. Because models are linked via ForeignKeys, you can navigate between them in Python.

```python
# --- Start from a Post, get its Author ---
post = Post.objects.get(id=1)
print(post.author)            # <User: alice>
print(post.author.username)   # "alice"
print(post.author.email)      # "alice@example.com"
# You followed the ForeignKey from Post → User

# --- Start from a User, get all their Posts ---
alice = User.objects.get(username="alice")
alice_posts = alice.posts.all()
# 'posts' is the related_name we set on the ForeignKey in the model
# This is called a "reverse relation"

# You can filter on the reverse relation too
draft_posts = alice.posts.filter(title__icontains="draft")

# --- Get all Comments on a Post ---
post = Post.objects.get(id=1)
comments = post.comments.all()    # 'comments' = the related_name on the Comment model
print(post.comments.count())      # How many comments does this post have?

# --- Create a comment on a post using the reverse relation ---
alice = User.objects.get(username="alice")
post = Post.objects.get(id=1)

# Option A: Post.objects.create with explicit fields
Comment.objects.create(post=post, author=alice, text="Great post!")

# Option B: use the reverse manager directly on the post
post.comments.create(author=alice, text="Also works!")
# Both are identical — pick whichever reads more naturally
```

---

### 6.11 OR Queries with Q Objects

By default, chaining `.filter()` conditions uses AND. To do OR, use `Q` objects.

```python
from django.db.models import Q

# AND (default): posts by alice AND containing "django"
Post.objects.filter(author__username="alice", title__icontains="django")

# OR: posts by alice OR posts containing "django"
Post.objects.filter(
    Q(author__username="alice") | Q(title__icontains="django")
)
# The | symbol means OR — same as in Python boolean logic

# NOT: all posts EXCEPT alice's
Post.objects.filter(~Q(author__username="alice"))
# The ~ symbol means NOT

# Mix them: (title contains "django" OR content contains "django") AND by alice
Post.objects.filter(
    Q(title__icontains="django") | Q(content__icontains="django"),
    author__username="alice"
)
```

---

### 6.12 Counting and Aggregating

```python
from django.db.models import Count, Avg, Sum, Max, Min

# Count total posts
Post.objects.aggregate(total=Count('id'))
# Returns a dictionary: {'total': 42}

# annotate() adds a computed field to each object in the QuerySet
posts_with_counts = Post.objects.annotate(comment_count=Count('comments'))

for post in posts_with_counts:
    print(f"{post.title} has {post.comment_count} comments")
# Django does this in ONE query using a SQL JOIN + GROUP BY
# Without annotate, you'd need one extra query per post to count comments
```

---

### 6.13 The N+1 Problem — and how to fix it

This is one of the most common performance mistakes in Django. Understanding it early will save you a lot of pain later.

**The problem:**

```python
# This looks fine, but it's secretly running 1 + N database queries
posts = Post.objects.all()          # Query 1: get all posts

for post in posts:
    print(post.author.username)     # Query 2, 3, 4... one per post!
```

If you have 100 posts, you just ran 101 queries. That's the N+1 problem.

**The fix — `select_related`:**

```python
# select_related does a SQL JOIN — fetches posts AND their authors in ONE query
posts = Post.objects.select_related('author').all()

for post in posts:
    print(post.author.username)     # No extra query — data is already loaded
```

**Use `select_related` for ForeignKey and OneToOne fields.**

**Use `prefetch_related` for reverse ForeignKey and ManyToMany:**

```python
# prefetch_related runs exactly 2 queries total:
# Query 1: get all posts
# Query 2: get all comments for those posts (in one batch)
posts = Post.objects.prefetch_related('comments').all()

for post in posts:
    for comment in post.comments.all():    # No extra query!
        print(comment.text)
```

> **Simple rule:** following a ForeignKey forward (post → author) → use `select_related`. Following a reverse relation (post → comments) → use `prefetch_related`.

---

### 6.14 Putting ORM inside a View

Here's how everything you just learned fits into a real API view:

```python
def get_queryset(self):
    # Start with all posts, pre-loading related data efficiently
    qs = Post.objects.select_related('author').prefetch_related('comments')

    # Read optional query parameters from the URL
    # e.g. GET /api/posts/?author=alice
    author = self.request.query_params.get('author')
    if author:
        qs = qs.filter(author__username=author)

    # e.g. GET /api/posts/?search=django
    search = self.request.query_params.get('search')
    if search:
        qs = qs.filter(
            Q(title__icontains=search) | Q(content__icontains=search)
        )

    return qs
```

The key insight: QuerySets are chainable and lazy. You can keep adding `.filter()`, `.order_by()`, `.exclude()` and Django only hits the database once, at the very end.

---

## 7. Admin Panel

Django ships with a fully working admin panel at `/admin/`. No extra code needed. You get a UI where you can view, create, edit, and delete any database record.

### Register your models

Open `posts/admin.py`:

```python
from django.contrib import admin
from .models import Post, Comment
# Import the models we want to manage in the admin
```

The simplest way to register a model:

```python
admin.site.register(Post)
# This works! But you get a very basic list with no customization.
```

A better way — use the `@admin.register` decorator with a `ModelAdmin` class:

```python
@admin.register(Post)
class PostAdmin(admin.ModelAdmin):
    list_display  = ['title', 'author', 'created']
    # list_display: which columns to show in the list view
    # Without this, you only see one column with the __str__ value

    search_fields = ['title', 'content']
    # search_fields: adds a search box at the top
    # Searching will look inside title and content

    list_filter   = ['created', 'author']
    # list_filter: adds a sidebar with clickable filters
    # Clicking a date or author name narrows the list


@admin.register(Comment)
class CommentAdmin(admin.ModelAdmin):
    list_display = ['author', 'post', 'created']
```

### Create an admin user and log in

```bash
python manage.py createsuperuser
```

Django will ask for a username, email, and password. Then:

```bash
python manage.py runserver
```

Go to http://127.0.0.1:8000/admin and log in. You'll see your Post and Comment models with a full UI — create posts, search them, filter by author, all without writing a single line of frontend code.

---

## 8. Serializers

Here's a problem: your database stores Python objects. Your API needs to return JSON. They're not the same thing.

```python
# Python object — not valid JSON
post = Post(title="Hello", author=<User: alice>, created=datetime.datetime(...))

# JSON — what the API client actually receives
{"title": "Hello", "author": {"id": 1, "username": "alice"}, "created": "2024-01-15T10:30:00Z"}
```

A **serializer** is the translator between these two worlds. It also validates incoming data (when a user POSTs a new post, the serializer checks that `title` is present, `content` isn't empty, etc.).

```
Outgoing:  Post object  →  Serializer  →  JSON string  →  HTTP response
Incoming:  HTTP request  →  JSON string  →  Serializer (validates)  →  Python object
```

Create `posts/serializers.py`:

```python
from rest_framework import serializers
from django.contrib.auth.models import User
from .models import Post, Comment
```

**The UserSerializer** — defines how a User object becomes JSON:

```python
class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model  = User
        fields = ['id', 'username', 'email']
        # Only these three fields will appear in the JSON output
        # The 'password' field is NOT here — intentionally.
        # If you included 'password', your API would expose hashed passwords!
```

**The CommentSerializer** — includes a nested user object:

```python
class CommentSerializer(serializers.ModelSerializer):
    author = UserSerializer(read_only=True)
    # Instead of returning just author_id (a number),
    # we return the full user object: {"id": 1, "username": "alice", ...}
    # read_only=True means: include this in responses, but ignore it when
    # someone POSTs a new comment (we'll set the author from the request)

    class Meta:
        model  = Comment
        fields = ['id', 'author', 'text', 'created']
```

**The PostSerializer** — includes nested author and list of comments:

```python
class PostSerializer(serializers.ModelSerializer):
    author   = UserSerializer(read_only=True)
    comments = CommentSerializer(many=True, read_only=True)
    # many=True because a post has MANY comments (it's a list)
    # read_only=True because we never create comments by POSTing to /posts/

    class Meta:
        model  = Post
        fields = ['id', 'title', 'content', 'author', 'comments', 'created', 'updated']
```

The JSON output of `PostSerializer` will look like this:

```json
{
    "id": 1,
    "title": "My First Post",
    "content": "Hello, world!",
    "author": {
        "id": 1,
        "username": "alice",
        "email": "alice@example.com"
    },
    "comments": [
        {
            "id": 1,
            "author": {"id": 2, "username": "bob", "email": "bob@example.com"},
            "text": "Great post!",
            "created": "2024-01-15T11:00:00Z"
        }
    ],
    "created": "2024-01-15T10:30:00Z",
    "updated": "2024-01-15T10:30:00Z"
}
```

**The RegisterSerializer** — handles new user creation:

```python
class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, min_length=8)
    # write_only=True means: accept this in POST requests, but NEVER include
    # it in any response. Even a hashed password should never leave the server.
    # min_length=8 means: DRF will reject any password shorter than 8 characters

    class Meta:
        model  = User
        fields = ['username', 'email', 'password']

    def create(self, validated_data):
        # We override create() because User needs special handling:
        # create_user() hashes the password before saving.
        # If we just called User.objects.create(**validated_data),
        # the plain-text password would be stored in the database — a serious security bug.
        return User.objects.create_user(**validated_data)
```

---

## 9. Views

Views are the functions (or classes) that handle incoming HTTP requests and return responses.

When a request hits `/api/posts/`, Django looks up which view handles that URL and calls it. The view reads the request, does some work (usually a database query), and returns a response.

DRF gives you two main styles:

**`APIView`** — you write each HTTP method yourself:
```python
class MyView(APIView):
    def get(self, request):     # handles GET
        ...
    def post(self, request):    # handles POST
        ...
```

**`ViewSet`** — DRF handles the boilerplate for standard CRUD:
```python
class PostViewSet(viewsets.ModelViewSet):
    queryset         = Post.objects.all()
    serializer_class = PostSerializer
    # That's it. DRF auto-generates list, create, retrieve, update, destroy.
```

For this tutorial we'll use ViewSets for posts and comments (standard CRUD), and APIView for authentication (custom logic).

Open `posts/views.py` and replace everything:

```python
from rest_framework import viewsets, generics, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, AllowAny
from rest_framework.authtoken.models import Token
from django.contrib.auth import authenticate
from django.contrib.auth.models import User

from .models import Post, Comment
from .serializers import PostSerializer, CommentSerializer, RegisterSerializer
from .permissions import IsAuthorOrReadOnly
```

### The Post ViewSet

```python
class PostViewSet(viewsets.ModelViewSet):
    queryset         = Post.objects.select_related('author').prefetch_related('comments')
    # select_related and prefetch_related pre-load related data efficiently
    # (see section 6.13 — avoids the N+1 problem)

    serializer_class = PostSerializer
    # This tells DRF: "use PostSerializer to convert Post objects to/from JSON"

    def perform_create(self, serializer):
        serializer.save(author=self.request.user)
        # When someone creates a post, we automatically set the author
        # to whoever is making the request.
        # This means the client doesn't need to send author_id — we handle it.

    def get_permissions(self):
        # Different actions get different permissions
        if self.action in ['list', 'retrieve']:
            return [AllowAny()]
            # Anyone can view posts — even users who aren't logged in
        return [IsAuthenticated(), IsAuthorOrReadOnly()]
        # Creating/editing/deleting requires login
        # IsAuthorOrReadOnly also ensures only the author can edit their own post
```

### The Comment View

```python
class CommentCreateView(generics.CreateAPIView):
    # CreateAPIView handles POST only — it's a simpler version of ViewSet
    # Perfect for "add a comment to a post"

    serializer_class   = CommentSerializer
    permission_classes = [IsAuthenticated]
    # You must be logged in to leave a comment

    def perform_create(self, serializer):
        # Get the post id from the URL: /api/posts/5/comments/ → post_id = 5
        post = Post.objects.get(pk=self.kwargs['post_id'])
        serializer.save(author=self.request.user, post=post)
        # Set both author and post automatically — the client just sends the text
```

### The Auth Views

```python
class RegisterView(generics.CreateAPIView):
    serializer_class   = RegisterSerializer
    permission_classes = [AllowAny]
    # You don't need to be logged in to register — obviously!

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        # is_valid() runs all the validation rules defined in the serializer
        # raise_exception=True means: if validation fails, automatically return
        # a 400 Bad Request response with error details — no extra code needed

        user = serializer.save()
        # This calls RegisterSerializer.create(), which calls User.objects.create_user()

        token, _ = Token.objects.get_or_create(user=user)
        # Create an auth token for the new user
        # get_or_create returns (object, created_bool) — we only need the token

        return Response(
            {'token': token.key, 'username': user.username},
            status=status.HTTP_201_CREATED
            # 201 Created = the standard status code for a successful POST that creates something
        )


class LoginView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        username = request.data.get('username')
        password = request.data.get('password')
        # request.data is DRF's parsed version of the request body
        # Works for JSON, form data — DRF handles the parsing

        user = authenticate(username=username, password=password)
        # authenticate() checks the username/password against the database
        # Returns the User object if correct, None if wrong

        if user:
            token, _ = Token.objects.get_or_create(user=user)
            return Response({'token': token.key, 'username': user.username})

        return Response(
            {'error': 'Invalid credentials'},
            status=status.HTTP_401_UNAUTHORIZED
            # 401 = "I don't know who you are"
        )


class LogoutView(APIView):
    permission_classes = [IsAuthenticated]
    # Must be logged in to log out (obviously)

    def post(self, request):
        request.user.auth_token.delete()
        # Delete the token from the database
        # The client should also delete their copy — future requests with that token will fail

        return Response({'message': 'Logged out successfully'})
```

---

## 10. URLs

URLs connect incoming web requests to the right view function.

When a request arrives at `/api/posts/`, Django looks through the URL patterns in order until it finds a match, then calls the associated view.

### Create `posts/urls.py`

```python
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from . import views

# DefaultRouter is a DRF tool that auto-generates standard CRUD URL patterns
# for every ViewSet you register with it.
router = DefaultRouter()
router.register(r'posts', views.PostViewSet)
# This one line creates all of these URLs:
#   GET    /api/posts/          → list all posts
#   POST   /api/posts/          → create a post
#   GET    /api/posts/{id}/     → get one post
#   PUT    /api/posts/{id}/     → update a post (full update)
#   PATCH  /api/posts/{id}/     → update a post (partial update)
#   DELETE /api/posts/{id}/     → delete a post

urlpatterns = [
    path('', include(router.urls)),
    # Include all the auto-generated routes above

    path('posts/<int:post_id>/comments/', views.CommentCreateView.as_view()),
    # <int:post_id> is a URL parameter — it captures a number from the URL
    # e.g. /api/posts/5/comments/ → post_id = 5
    # .as_view() converts a class-based view into a callable Django can use

    path('auth/register/', views.RegisterView.as_view()),
    path('auth/login/',    views.LoginView.as_view()),
    path('auth/logout/',   views.LogoutView.as_view()),
]
```

### Update `blog_api/urls.py`

```python
from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('admin/', admin.site.urls),

    path('api/', include('posts.urls')),
    # All URLs from posts/urls.py are now prefixed with /api/
    # So router's /posts/ becomes /api/posts/

    path('api-auth/', include('rest_framework.urls')),
    # Adds login/logout links to DRF's browsable API web interface
]
```

### What the full URL map looks like

```
/admin/                          → Django admin panel
/api/posts/                      → list or create posts
/api/posts/{id}/                 → get, update, or delete one post
/api/posts/{id}/comments/        → add a comment to a post
/api/auth/register/              → create a new account
/api/auth/login/                 → get an auth token
/api/auth/logout/                → invalidate your token
```

---

## 11. Authentication

Authentication answers the question: **"Who are you?"**

We're using **Token Authentication**. Here's exactly how it works:

```
Step 1 — User registers or logs in:

    Client sends:  POST /api/auth/login/
                   { "username": "alice", "password": "secret123" }

    Server checks the password, then responds:
                   { "token": "9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b" }

Step 2 — User makes authenticated requests:

    Client sends:  GET /api/posts/
                   Header: Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b

    Server looks up the token in the database → finds alice → request succeeds

Step 3 — Logout:

    Client sends:  POST /api/auth/logout/
                   Header: Authorization: Token 9944b09199c62bcf9418ad846dd0e4bbdfc6ee4b

    Server deletes the token from the database
    Future requests with this token will get 401 Unauthorized
```

The token lives in the `authtoken_token` database table. When Django sees `Authorization: Token abc123` in a request header, it looks up `abc123` in that table, finds the associated user, and sets `request.user` to that user.

> **If you know JavaScript:** This is similar to JWT tokens, but simpler. The token is just a random string stored server-side. JWTs encode data inside the token itself (stateless). Both approaches work — tokens are easier to invalidate (just delete from DB).

---

## 12. Permissions

Permissions answer the question: **"Are you allowed to do this?"**

Authentication says "you are alice." Permissions say "alice can edit this post, but not that one."

### Built-in permissions

```python
from rest_framework.permissions import (
    AllowAny,                  # Everyone — even unauthenticated
    IsAuthenticated,           # Must be logged in
    IsAuthenticatedOrReadOnly, # GET requests: anyone. POST/PUT/DELETE: must be logged in
    IsAdminUser,               # Only superusers (is_staff=True)
)
```

### Create a custom permission

Create `posts/permissions.py`:

```python
from rest_framework.permissions import BasePermission, SAFE_METHODS


class IsAuthorOrReadOnly(BasePermission):
    """
    Allow anyone to read (GET, HEAD, OPTIONS).
    Only the author of the object can modify or delete it.
    """

    def has_object_permission(self, request, view, obj):
        # has_object_permission is called when accessing a specific object
        # e.g. GET /api/posts/5/ or DELETE /api/posts/5/

        # SAFE_METHODS = ('GET', 'HEAD', 'OPTIONS')
        # These are read-only methods — allow anyone
        if request.method in SAFE_METHODS:
            return True

        # For write methods (POST, PUT, PATCH, DELETE):
        # Only allow if the logged-in user is the author
        return obj.author == request.user
```

### How permissions are checked

DRF checks permissions in two stages:

1. **View-level** (`has_permission`) — before Django even looks up the object. "Is this user allowed to use this endpoint at all?"
2. **Object-level** (`has_object_permission`) — after the object is fetched. "Is this user allowed to do this to THIS specific object?"

`IsAuthorOrReadOnly` only implements `has_object_permission`, so it only runs on detail routes (where there's a specific object, like `/api/posts/5/`).

---

## 13. Testing Your API

### Method 1 — The DRF Browsable API (easiest)

DRF builds a web interface automatically. Start your server and open:

```
http://127.0.0.1:8000/api/posts/
```

You'll see a web page with all your data. You can submit forms, try different HTTP methods, and see the JSON responses — all in the browser. Great for quick checks.

### Method 2 — curl (command line)

```bash
# Register a new user
curl -X POST http://127.0.0.1:8000/api/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{"username": "alice", "email": "alice@example.com", "password": "secret123"}'

# You get back:
# {"token": "9944b09199c62bcf9418ad846dd0...", "username": "alice"}
```

```bash
# Create a post (paste your token from the previous response)
curl -X POST http://127.0.0.1:8000/api/posts/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Token 9944b09199c62bcf9418ad846dd0..." \
  -d '{"title": "My First Post", "content": "Hello, world!"}'
```

```bash
# List all posts — no token needed, public read
curl http://127.0.0.1:8000/api/posts/
```

```bash
# Add a comment to post 1
curl -X POST http://127.0.0.1:8000/api/posts/1/comments/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Token 9944b09199c62bcf9418ad846dd0..." \
  -d '{"text": "Great post!"}'
```

### Method 3 — Python script

```python
import requests

BASE = "http://127.0.0.1:8000/api"

# 1. Register
res = requests.post(f"{BASE}/auth/register/", json={
    "username": "bob",
    "email": "bob@test.com",
    "password": "password123"
})
print(res.status_code)    # 201 = success
token = res.json()["token"]

# 2. Set up the auth header for all future requests
headers = {"Authorization": f"Token {token}"}

# 3. Create a post
res = requests.post(f"{BASE}/posts/", headers=headers, json={
    "title": "Hello from Python",
    "content": "Created via the requests library!"
})
print(res.json())

# 4. Read all posts
res = requests.get(f"{BASE}/posts/")
for post in res.json():
    print(post["title"], "—", post["author"]["username"])
```

---

## 14. Cheatsheet

### manage.py commands

```bash
python manage.py runserver           # Start the dev server
python manage.py makemigrations      # Generate migration files from model changes
python manage.py migrate             # Apply migrations to the database
python manage.py createsuperuser     # Create an admin user
python manage.py shell               # Interactive Python shell (try your ORM queries here!)
python manage.py startapp <name>     # Create a new app
```

### ORM Quick Reference

```python
# READ
Post.objects.all()                          # get everything
Post.objects.get(pk=1)                      # get one (raises if missing)
Post.objects.filter(author=user)            # WHERE condition
Post.objects.exclude(title="Draft")         # WHERE NOT condition
Post.objects.filter(...).first()            # first match or None
Post.objects.filter(...).exists()           # True / False
Post.objects.filter(...).count()            # integer
Post.objects.order_by('-created')           # ORDER BY newest first
Post.objects.all()[:5]                      # LIMIT 5

# WRITE
Post.objects.create(title="...", ...)       # INSERT
post.save()                                 # INSERT or UPDATE
Post.objects.filter(...).update(title="")   # bulk UPDATE
post.delete()                               # DELETE one
Post.objects.filter(...).delete()           # bulk DELETE

# RELATIONSHIPS
post.author                                 # follow FK forward
user.posts.all()                            # reverse FK
post.comments.create(text="...")            # create related object

# PERFORMANCE
.select_related('author')                   # JOIN for ForeignKey (1 query)
.prefetch_related('comments')               # batch load reverse FK (2 queries)
.annotate(n=Count('comments'))              # add computed field per row
.aggregate(total=Count('id'))               # compute a single value

# OR / NOT queries
from django.db.models import Q
Post.objects.filter(Q(a=1) | Q(b=2))       # OR
Post.objects.filter(~Q(a=1))               # NOT
```

### Field Lookup Suffixes

```
__exact       exact match (default)
__iexact      case-insensitive exact match
__contains    substring match (case-sensitive)
__icontains   substring match (case-insensitive)
__startswith  starts with
__endswith    ends with
__gt          greater than
__gte         greater than or equal
__lt          less than
__lte         less than or equal
__year        match by year (for DateTimeField)
__in          value is in a list:  .filter(id__in=[1, 2, 3])
__isnull      is NULL:  .filter(updated__isnull=True)
```

### HTTP Status Codes

```
200 OK              GET or PUT succeeded
201 Created         POST created a new resource
204 No Content      DELETE succeeded
400 Bad Request     Validation error (your data was wrong)
401 Unauthorized    Not logged in
403 Forbidden       Logged in but not allowed to do this
404 Not Found       The resource doesn't exist
```

### Serializer Field Options

```python
read_only=True       # include in responses, ignore in POST/PUT
write_only=True      # accept in POST/PUT, never expose in responses
required=False       # field is optional
allow_blank=True     # allow empty string
min_length=8         # minimum string length
source='field_name'  # map to a different model field
many=True            # a list of objects (for reverse relations)
```

---

## Complete Project File Structure

```
blog_api/
├── requirements.txt
├── manage.py
├── blog_api/                    ← Project configuration
│   ├── settings.py              ← Installed apps, database, DRF config
│   └── urls.py                  ← Top-level URL routing
└── posts/                       ← The posts app
    ├── models.py                ← Post and Comment database models
    ├── serializers.py           ← Python object ↔ JSON translators
    ├── views.py                 ← Request handlers
    ├── urls.py                  ← URL routes for this app
    ├── permissions.py           ← IsAuthorOrReadOnly custom permission
    └── admin.py                 ← Admin panel configuration
```

---

## What to Build Next

Once you're comfortable with this, try extending the project:

| Challenge | What you'll learn |
|---|---|
| Add a `published` boolean field to Post | Model changes, migrations |
| Add filtering by `?author=alice` to the posts list | `get_queryset` override |
| Add pagination (only return 10 posts per page) | DRF pagination classes |
| Let users update their own profile | `PUT /api/users/me/` endpoint |
| Add image uploads to posts | `ImageField`, file storage |
| Switch to JWT authentication | `djangorestframework-simplejwt` |

---

*Every Django developer was confused by serializers the first time. Every single one. Keep going.*
