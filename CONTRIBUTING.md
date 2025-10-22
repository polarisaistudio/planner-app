# Contributing to Smart Planner

Thank you for considering contributing to Smart Planner! We welcome contributions from the community.

## How to Contribute

### Reporting Bugs

If you find a bug, please open an issue with:
- A clear, descriptive title
- Steps to reproduce the issue
- Expected behavior
- Actual behavior
- Screenshots (if applicable)
- Device/platform information

### Suggesting Features

We love feature suggestions! Please open an issue with:
- A clear description of the feature
- The problem it solves
- Potential implementation approach
- Any mockups or examples

### Code Contributions

1. **Fork the Repository**
   ```bash
   git clone https://github.com/yourusername/planner-app.git
   cd planner-app
   ```

2. **Create a Branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make Your Changes**
   - Follow the existing code style
   - Add tests for new features
   - Update documentation as needed
   - Ensure all tests pass

4. **Commit Your Changes**
   ```bash
   git commit -m "Add feature: description of your changes"
   ```

5. **Push to Your Fork**
   ```bash
   git push origin feature/your-feature-name
   ```

6. **Open a Pull Request**
   - Provide a clear description of the changes
   - Reference any related issues
   - Include screenshots for UI changes

## Development Setup

1. Install Flutter SDK (3.0 or higher)
2. Clone the repository
3. Run `flutter pub get`
4. Set up Firebase (see README.md)
5. Run `flutter run`

## Code Style

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Use `dart format` to format your code
- Run `flutter analyze` before committing
- Use meaningful variable and function names
- Add comments for complex logic
- Prefer `const` constructors where possible

## Testing

- Write unit tests for business logic
- Write widget tests for UI components
- Run tests with `flutter test`
- Ensure all tests pass before submitting PR

## Pull Request Guidelines

- Keep PRs focused on a single feature or fix
- Update documentation for API changes
- Add tests for new functionality
- Ensure CI checks pass
- Respond to review feedback promptly

## Code Review Process

1. Maintainers will review your PR
2. Feedback may be provided for improvements
3. Make requested changes
4. Once approved, your PR will be merged

## Community Guidelines

- Be respectful and inclusive
- Welcome newcomers
- Provide constructive feedback
- Follow the code of conduct

## Questions?

Feel free to open an issue or reach out to the maintainers.

Thank you for contributing! 🎉
