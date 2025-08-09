import 'dart:async';

abstract class Person {
  String name;
  int id;

  Person(this.name, this.id);

  void displayInfo();
}

abstract class Borrowable {
  Future<void> borrowBook(String bookTitle);
  Future<void> returnBook(String bookTitle);
}

class Book {
  String title;
  String author;
  String genre;
  bool isAvailable;

  Book(this.title, this.author, this.genre, {this.isAvailable = true});

  void displayBook() {
    print(
      "Title: $title, Author: $author, Genre: $genre, Available: $isAvailable",
    );
  }
}

class Member extends Person implements Borrowable {
  List<String> borrowedBooks = [];

  Member(String name, int id) : super(name, id);

  void displayInfo() {
    print("Member Name: $name, ID: $id");
  }

  Future<void> borrowBook(String bookTitle) async {
    print("$name is borrowing $bookTitle...");
    await Future.delayed(Duration(seconds: 1));
    borrowedBooks.add(bookTitle);
    Library.totalBooksIssued++;
    print("$bookTitle borrowed successfully!");
  }

   Future<void> returnBook(String bookTitle) async {
    print("$name is returning $bookTitle...");
    await Future.delayed(Duration(seconds: 1));
    borrowedBooks.remove(bookTitle);
    print("$bookTitle returned successfully!");
  }
}

class Library {
  List<Book> books = [];
  List<Member> members = [];
  Map<int, List<String>> borrowingRecords = {};

  static int totalBooksIssued = 0;

  Library();

  Library.withSampleData() {
    books.add(Book("Harry Potter", "J.K. Rowling", "Fantasy"));
    books.add(Book("The Hobbit", "J.R.R. Tolkien", "Fantasy"));
    books.add(Book("Clean Code", "Robert C. Martin", "Programming"));
    members.add(Member("Alice", 1));
    members.add(Member("Bob", 2));
  }

  factory Library.createEmptyLibrary() {
    return Library();
  }

  void addBook(Book book) {
    books.add(book);
    print("${book.title} added to library.");
  }

  void addMember(Member member) {
    members.add(member);
    print("${member.name} joined the library.");
  }

  void showBooks({String? author, String? genre}) {
    print("\n--- Books in Library ---");
    for (var book in books) {
      if ((author == null || book.author == author) &&
          (genre == null || book.genre == genre)) {
        book.displayBook();
      }
    }
  }

  void showMembers() {
    print("\n--- Members ---");
    for (var member in members) {
      member.displayInfo();
    }
  }

  void showBorrowingRecords() {
    print("\n--- Borrowing Records ---");
    borrowingRecords.forEach((memberId, books) {
      print("Member ID: $memberId -> Books: $books");
    });
  }
}

void main() async {
  var library = Library.withSampleData();
  String role = "admin";

  if (role == "admin") {
    library.showBooks();
    library.showMembers();
  } else if (role == "member") {
    var member = library.members[0];
    await member.borrowBook("Harry Potter");
    library.borrowingRecords[member.id] = member.borrowedBooks;
    library.showBorrowingRecords();
    await member.returnBook("Harry Potter");
  }

  print("\nTotal Books Issued: ${Library.totalBooksIssued}");
}
