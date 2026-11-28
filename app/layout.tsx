import type { Metadata } from 'next';
import './globals.css';
export const metadata: Metadata = { title: 'Test Your Speed — Type faster. Rank higher.', description: 'A competitive typing arena. Practice, improve, and race.' };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) { return <html lang="en"><body>{children}</body></html>; }
