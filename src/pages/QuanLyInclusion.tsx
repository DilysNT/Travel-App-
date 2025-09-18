import React, { useEffect, useState } from "react";
import axios from "axios";

interface Inclusion {
  inclusion_id: number;
  inclusion_description: string;
}

const API_URL = "http://localhost:5000/api/inclusions";

const QuanLyInclusion: React.FC = () => {
  const [inclusions, setInclusions] = useState<Inclusion[]>([]);
  const [desc, setDesc] = useState("");

  const fetchInclusions = async () => {
    const res = await axios.get(API_URL);
    setInclusions(res.data);
  };

  useEffect(() => {
    fetchInclusions();
  }, []);

  const handleAdd = async (e: React.FormEvent) => {
    e.preventDefault();
    await axios.post(API_URL, {
      inclusion_description: desc,
    });
    setDesc("");
    fetchInclusions();
  };

  return (
    <div>
      <h2 className="text-xl font-bold mb-4">Quản lý Dịch vụ Bao Gồm</h2>
      <form onSubmit={handleAdd} className="mb-4 flex gap-2">
        <input value={desc} onChange={e => setDesc(e.target.value)} placeholder="Mô tả dịch vụ" className="border p-1" required />
        <button type="submit" className="bg-blue-500 text-white px-3 py-1 rounded">Thêm</button>
      </form>
      <table className="min-w-full border">
        <thead>
          <tr>
            <th className="border px-2">Mô tả dịch vụ</th>
          </tr>
        </thead>
        <tbody>
          {inclusions.map(i => (
            <tr key={i.inclusion_id}>
              <td className="border px-2">{i.inclusion_description}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
};

export default QuanLyInclusion;