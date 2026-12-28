import './globals.css';
export const metadata = { title: 'IMDB: I Mean, Damn It, Bryan', description: "Bryan hasn't seen the movies everyone else has. Add one, vote up the worst offenses." };
export default function RootLayout({ children }) {
  return <html lang="en"><body>{children}</body></html>;
}
