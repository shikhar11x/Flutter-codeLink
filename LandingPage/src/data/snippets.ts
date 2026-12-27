export type Snippet = { label: string; file: string; lines: string[]; output: string[] }

// Keep lines under 40 characters so the preview fits a phone screen.
export const SNIPPETS: Snippet[] = [
  {
    label: 'Python', file: 'main.py',
    lines: ['def greet(name):', '    return f"Hello, {name}!"', '', 'team = ["Asha", "Dev", "Mira"]', '', 'for member in team:', '    print(greet(member))'],
    output: ['Hello, Asha!', 'Hello, Dev!', 'Hello, Mira!'],
  },
  {
    label: 'JavaScript', file: 'index.js',
    lines: ['const greet = (name) =>', '  `Hello, ${name}!`;', '', 'const team = ["Asha", "Dev", "Mira"];', '', 'team.forEach((m) =>', '  console.log(greet(m)));'],
    output: ['Hello, Asha!', 'Hello, Dev!', 'Hello, Mira!'],
  },
  {
    label: 'Java', file: 'Main.java',
    lines: ['public class Main {', '  public static void main(String[] a) {', '    String[] team = {"Asha", "Dev"};', '    for (String m : team) {', '      System.out.println("Hi, " + m);', '    }', '  }', '}'],
    output: ['Hi, Asha', 'Hi, Dev'],
  },
  {
    label: 'C++', file: 'main.cpp',
    lines: ['#include <iostream>', '', 'int main() {', '  for (auto m : {"Asha", "Dev"}) {', '    std::cout << "Hi, " << m << "\\n";', '  }', '}'],
    output: ['Hi, Asha', 'Hi, Dev'],
  },
  {
    label: 'Dart', file: 'main.dart',
    lines: ['void main() {', '  final team = ["Asha", "Dev"];', '', '  for (final m in team) {', "    print('Hello, $m!');", '  }', '}'],
    output: ['Hello, Asha!', 'Hello, Dev!'],
  },
]
