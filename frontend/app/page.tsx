"use client";

import { useEffect, useState } from "react";

export default function Home() {
  const [gatewayVersion, setGatewayVersion] = useState("");
  const [serviceAVersion, setServiceAVersion] = useState("");
  const [serviceBVersion, setServiceBVersion] = useState("");

  const [tasks, setTasks] = useState<any[]>([]);
  const [boards, setBoards] = useState<any[]>([]);

  useEffect(() => {
    Promise.all([
      fetch("http://localhost:8082/api/tasks").then((res) => res.json()),
      fetch("http://localhost:8082/api/boards").then((res) => res.json()),
      fetch("http://localhost:8082/api/gateway/version").then((res) => res.json()),
      fetch("http://localhost:8082/api/service-a/version").then((res) => res.json()),
      fetch("http://localhost:8082/api/service-b/version").then((res) => res.json()),
    ]).then(([tasks, boards, gateway, serviceA, serviceB]) => {
      setTasks(tasks);
      setBoards(boards);
      setGatewayVersion(gateway.version);
      setServiceAVersion(serviceA.version);
      setServiceBVersion(serviceB.version);
    });
  }, []);

  return (
    <main className="p-8">
      <section>
        <h1 className="text-2xl font-bold">Version</h1>
        <hr className="my-3" />

        <p>Frontend: v2</p>
        <p>API Gateway: {gatewayVersion}</p>
        <p>Service A: {serviceAVersion}</p>
        <p>Service B: {serviceBVersion}</p>
      </section>

      <section className="mt-8">
        <h1 className="text-2xl font-bold">Tasks</h1>
        <hr className="my-3" />

        {tasks.map((task) => (
          <div key={task.id}>
            {task.id}. {task.title}
          </div>
        ))}
      </section>

      <section className="mt-8">
        <h1 className="text-2xl font-bold">Boards</h1>
        <hr className="my-3" />

        {boards.map((board) => (
          <div key={board.id}>
            {board.id}. {board.name}
          </div>
        ))}
      </section>
    </main>
  );
}