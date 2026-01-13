class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: "http://localhost:3000", // fallback for dev
  );
}
//http://localhost:3000

//https://ven-guild-back-end.vercel.app/api
