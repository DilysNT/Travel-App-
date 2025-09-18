import React, { useEffect, useState } from "react";
import axios from "axios";

interface Exclusion {
  exclusion_id: number;
  noi_dung: string;
}

const API_URL = "http://localhost:5000/api/tours/exclusions";

const QuanLyExclusion: React.FC = () => {
  const [exclusions, setExclusions] = useState<Exclusion[]>([]);
  const [desc, setDesc] = useState("");

  const fetchExclusions = async () => {
    const res = await axios.get(API_URL);
    setExclusions(res.data);
  };

  useEffect(() => {
    fetchExclusions();
  }, []);

  const handleAdd = async (e: React.FormEvent) => {
    e.preventDefault();
    await axios.post(API_URL, {
      noi_dung: desc,
    });
    setDesc("");
    fetchExclusions();
  };

  return (
    <div>
      <h2 className="text-xl font-bold mb-4">Quản lý Dịch vụ Loại Trừ</h2>
      <form onSubmit={handleAdd} className="mb-4 flex gap-2">
        <input value={desc} onChange={e => setDesc(e.target.value)} placeholder="Mô tả dịch vụ loại trừ" className="border p-1" required />
        <button type="submit" className="bg-blue-500 text-white px-3 py-1 rounded">Thêm</button>
      </form>
      <table className="min-w-full border">
        <thead>
          <tr>
            <th className="border px-2">Mô tả dịch vụ loại trừ</th>
          </tr>
        </thead>
        <tbody>
          {exclusions.map(e => (
            <tr key={e.exclusion_id}>
              <td className="border px-2">{e.noi_dung}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
};

export default QuanLyExclusion;