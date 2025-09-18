const axios = require('axios');

const BASE_URL = 'http://localhost:5000/api';

// Demo script để test các API cơ bản
async function demoAPI() {
    console.log('🚀 DEMO TRAVEL TOUR BACKEND API\n');

    try {
        // 1. Test đăng nhập
        console.log('1️⃣ Testing Login...');
        const loginResponse = await axios.post(`${BASE_URL}/auth/login`, {
            ten_dang_nhap: 'admin',
            mat_khau: 'admin123'
        });
        
        const token = loginResponse.data.token;
        console.log('✅ Login successful');
        console.log('User:', loginResponse.data.user.ho_ten);
        console.log('Role:', loginResponse.data.user.vai_tro);
        console.log('Token:', token.substring(0, 20) + '...\n');

        // Headers với token
        const headers = { Authorization: `Bearer ${token}` };

        // 2. Test lấy danh sách tour
        console.log('2️⃣ Testing Get Tours...');
        const toursResponse = await axios.get(`${BASE_URL}/tours`);
        console.log(`✅ Found ${toursResponse.data.length || 0} tours`);
        if (toursResponse.data.length > 0) {
            console.log('First tour:', toursResponse.data[0].ten_tour);
        }
        console.log('');

        // 3. Test lấy danh sách users (Admin only)
        console.log('3️⃣ Testing Get Users (Admin)...');
        try {
            const usersResponse = await axios.get(`${BASE_URL}/auth/users`, { headers });
            console.log(`✅ Found ${usersResponse.data.length || 0} users`);
        } catch (error) {
            console.log('❌ Failed to get users:', error.response?.data?.message);
        }
        console.log('');

        // 4. Test lấy đơn đặt tour của user
        console.log('4️⃣ Testing Get My Bookings...');
        try {
            const bookingsResponse = await axios.get(`${BASE_URL}/booking/my-bookings`, { headers });
            console.log(`✅ Found ${bookingsResponse.data.total || 0} bookings`);
        } catch (error) {
            console.log('❌ Failed to get bookings:', error.response?.data?.message);
        }
        console.log('');

        // 5. Test tạo tour mới (nếu là admin)
        console.log('5️⃣ Testing Create Tour (Admin)...');
        try {
            const newTour = {
                ma_tour: `T${Date.now()}`,
                ten_tour: 'Tour Demo API Test',
                diem_khoi_hanh: 'TP.HCM',
                diem_den: 'Đà Lạt',
                gia: 1500000,
                so_luong_toi_thieu: 5,
                so_luong_toi_da: 20,
                mo_ta: 'Tour demo tạo từ API test',
                nhom_tour: 'TrongNuoc',
                ngay_khoi_hanh_list: ['2024-12-01', '2024-12-15']
            };

            const createTourResponse = await axios.post(`${BASE_URL}/tours`, newTour, { headers });
            console.log('✅ Tour created successfully');
            console.log('Tour ID:', createTourResponse.data.tour.tour_id);
            console.log('Tour Code:', createTourResponse.data.tour.ma_tour);
        } catch (error) {
            console.log('❌ Failed to create tour:', error.response?.data?.message);
        }
        console.log('');

        console.log('🎉 Demo completed successfully!');
        console.log('\n📖 Xem USAGE_GUIDE.md để biết thêm chi tiết về các API khác.');

    } catch (error) {
        console.error('❌ Demo failed:', error.response?.data || error.message);
        
        if (error.response?.status === 401) {
            console.log('\n💡 Tip: Kiểm tra lại username/password trong database');
        } else if (error.code === 'ECONNREFUSED') {
            console.log('\n💡 Tip: Đảm bảo server đang chạy tại http://localhost:5000');
            console.log('Chạy: node server.js');
        }
    }
}

// Chạy demo
if (require.main === module) {
    demoAPI();
}

module.exports = demoAPI;
