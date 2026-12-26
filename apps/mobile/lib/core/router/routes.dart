abstract final class Routes {
  static const home = '/';
  static const starting = '/starting';
  static const welcome = '/welcome';

  // Inside the welcome page, so going back returns to it.
  static const login = '/welcome/login';
  static const register = '/welcome/register';

  static const myPage = '/me';
  static const editProfile = '/me/edit';
  static const changePassword = '/me/password';
  static const settings = '/settings';

  // Inside the home page.
  static const newProduct = '/products/new';
  static const issues = '/changes';
  static String product(String id) => '/products/$id';
  static String editProduct(String id) => '/products/$id/edit';
}
