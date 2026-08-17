using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace HocWinForm1
{
    public partial class frmKhachHang : Form
    {
        public frmKhachHang()
        {
            InitializeComponent();
        }

        private void frmKhachHang_Load(object sender, EventArgs e)
        {

        }

        private void label1_Click(object sender, EventArgs e)
        {

        }

        private void dataGridView1_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }

        private void frmKhachHang_FormClosing(object sender, FormClosingEventArgs e)
        {
            MessageBox.Show("Hẹn gặp lại!", "Thông báo");
        }

        private void btnSave_Click(object sender, EventArgs e)
        {
            string sMaKH = txtMaKH.Text;
            string sTenKH = txtTenKH.Text;
            MessageBox.Show($"Bạn vừa nhập mã khách hàng: {sMaKH}");
        }
    }
}
