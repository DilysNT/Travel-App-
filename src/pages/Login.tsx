import React, { useState } from "react";
import axios from "axios";
import { useNavigate } from "react-router-dom";
import { User } from "../types/User";

const Login: React.FC = () => {
  const [form, setForm] = useState({
    ten_dang_nhap: "",
    mat_khau: "",
  });
  const [error, setError] = useState<string | null>(null);
  const navigate = useNavigate();

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setForm({ ...form, [e.target.name]: e.target.value });
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);

    try {
      const res = await axios.post("http://localhost:5000/api/auth/login", {
        ten_dang_nhap: form.ten_dang_nhap,
        mat_khau: form.mat_khau,
      }, {
        withCredentials: true,
      });

      // Lưu Bearer token vào localStorage
      if (res.data.token) {
        localStorage.setItem("authHeader", `Bearer ${res.data.token}`);
      }

      localStorage.setItem("tenDangNhap", form.ten_dang_nhap);

      // Lấy thông tin người dùng
      const userRes = await axios.get(
        `http://localhost:5000/api/auth/user/${form.ten_dang_nhap}`,
        {
          headers: {
            Authorization: localStorage.getItem("authHeader") || "",
          },
          withCredentials: true,
        }
      );

      localStorage.setItem("vaiTro", userRes.data.vaiTro); // Đảm bảo vaiTro là "QuanTriVien" cho admin

      const role = userRes.data.vaiTro;

      // Điều hướng dựa trên vai trò
      if (role === "QuanTriVien") {
        navigate("/admin/dashboard");
      } else if (role === "HuongDanVien") {
        navigate("/employee/dashboard");
      } else if (role === "KhachHang") {
        navigate("/customer/dashboard");
      } else {
        setError("Vai trò không được hỗ trợ: " + role);
      }
    } catch (error: any) {
      console.error(error);
      let errorMessage = "Đăng nhập thất bại: Tên đăng nhập hoặc mật khẩu không đúng";
      if (error.response?.data?.message) {
        errorMessage = error.response.data.message;
      } else if (typeof error.message === "string") {
        errorMessage = error.message;
      }
      setError(errorMessage);
    }
  };

  return (
    <div style={styles.container}>
      <form onSubmit={handleSubmit} style={styles.form}>
        <h2 style={styles.title}>Đăng nhập</h2>
        {error && <p style={styles.error}>{error}</p>}
        <input
          name="ten_dang_nhap"
          placeholder="Tên đăng nhập"
          aria-label="Tên đăng nhập"
          onChange={handleChange}
          value={form.ten_dang_nhap}
          style={styles.input}
        />
        <input
          name="mat_khau"
          type="password"
          placeholder="Mật khẩu"
          aria-label="Mật khẩu"
          onChange={handleChange}
          value={form.mat_khau}
          style={styles.input}
        />
        <button type="submit" style={styles.button}>
          Đăng nhập
        </button>
      </form>
    </div>
  );
};

// CSS styles
const styles = {
  container: {
    display: "flex",
    justifyContent: "center",
    alignItems: "center",
    minHeight: "100vh",
    backgroundColor: "#f0f2f5",
  },
  form: {
    backgroundColor: "#fff",
    padding: "2rem",
    borderRadius: "8px",
    boxShadow: "0 4px 8px rgba(0, 0, 0, 0.1)",
    width: "100%",
    maxWidth: "400px",
    border: "1px solid #ddd",
    display: "flex",
    flexDirection: "column" as const,
    gap: "1rem",
  },
  title: {
    textAlign: "center" as const,
    marginBottom: "1rem",
    color: "#333",
  },
  input: {
    padding: "0.75rem",
    fontSize: "1rem",
    border: "1px solid #ccc",
    borderRadius: "4px",
    outline: "none",
    transition: "border-color 0.2s",
  },
  button: {
    padding: "0.75rem",
    fontSize: "1rem",
    backgroundColor: "#007bff",
    color: "#fff",
    border: "none",
    borderRadius: "4px",
    cursor: "pointer",
    transition: "background-color 0.2s",
  },
  error: {
    color: "red",
    textAlign: "center" as const,
    marginBottom: "1rem",
  },
};

export default Login;