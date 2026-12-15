"use client";
import { Sun, Moon } from "lucide-react";
import { Button } from "@/components/ui/button";

function getTheme(): "light" | "dark" {
  if (typeof window === "undefined") return "light";
  return (localStorage.getItem("theme") as "light" | "dark") || "light";
}

export function ThemeToggle() {
  const isDark = typeof window !== "undefined" && localStorage.getItem("theme") === "dark";

  const toggle = () => {
    const newIsDark = !isDark;
    if (newIsDark) {
      document.documentElement.classList.add("dark");
      localStorage.setItem("theme", "dark");
    } else {
      document.documentElement.classList.remove("dark");
      localStorage.setItem("theme", "light");
    }
    window.location.reload();
  };

  return (
    <Button variant="ghost" size="icon" onClick={toggle} className="h-8 w-8" aria-label="切换主题">
      {isDark ? <Sun className="h-4 w-4" /> : <Moon className="h-4 w-4" />}
    </Button>
  );
}
