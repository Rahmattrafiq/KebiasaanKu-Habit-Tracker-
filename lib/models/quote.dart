class Quote {
  final String text;
  final String author;

  const Quote({required this.text, required this.author});

  // Bentuk respons dummyjson.com/quotes/random: {"id", "quote", "author"}
  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
        text: json['quote'] as String,
        author: json['author'] as String,
      );

  Map<String, dynamic> toJson() => {'quote': text, 'author': author};
}