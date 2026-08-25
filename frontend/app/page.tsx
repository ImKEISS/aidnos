"use client";

import { useEffect, useState } from "react";

export default function Home() {
  const [tasks, setTasks] = useState<any[]>([]);
  const [boards, setBoards] = useState<any[]>([]);

  useEffect(() => {
    Promise.all([
      fetch("http://localhost:8082/api/tasks").then((res) => res.json()),
      fetch("http://localhost:8082/api/boards").then((res) => res.json()),
    ]).then(([tasks, boards]) => {
      setTasks(tasks);
      setBoards(boards);
    });
  }, []);

  return (
    <main className="p-8">
      <h1 className="text-2xl font-bold">Tasks</h1>
      <hr className="my-3" />

      {tasks.map((task) => (
        <div key={task.id}>
          {task.id}. {task.title}
        </div>
      ))}

      <h1 className="mt-8 text-2xl font-bold">Boards</h1>
      <hr className="my-3" />

      {boards.map((board) => (
        <div key={board.id}>
          {board.id}. {board.name}
        </div>
      ))}
    </main>
  );
}