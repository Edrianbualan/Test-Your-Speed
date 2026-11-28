import type { Metadata } from 'next';
import './globals.css';
export const metadata: Metadata = { title: 'Test Your Speed | Typing Arena', description: 'Practice, improve, and compete in a typing arena.' };
export default function RootLayout({children}:{children:React.ReactNode}) { return <html lang="en"><body>{children}</body></html>; }
