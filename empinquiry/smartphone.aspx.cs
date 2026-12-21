using Amazon.Runtime.Documents;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace empinquiry
{
    public partial class smartphone : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack)
                return;

            if (Session["auditComplete"] == null || Convert.ToBoolean(Session["auditComplete"]) == false)
            {
                Response.Redirect("Login.aspx");
            }

            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetAllowResponseInBrowserHistory(false);
            Response.Cache.SetExpires(DateTime.UtcNow.AddHours(-1));
            Response.Cache.SetNoStore();

            if (!Page.IsPostBack)
            {
                if (Session["surname"] == null || Session["firstname"] == null)
                {
                    Session.Clear();
                    Session.Abandon();

                    Response.Redirect("login.aspx");
                }
                string empId = Session["selectedEmpId"].ToString();
                string empName = $"{Session["selectedFirstname"]} {Session["selectedSurname"]}";
                string status = Session["selectedEmpStatus"].ToString();
                string job = Session["selectedEmpJob"].ToString();
                lblSelectedEmployee.Text = $"Selected Employee ID: {empId} | Name: {empName} | Status: {status} | Job: {job} ";
                //lblinfo.Text = "Please fill out the form below to add a new smartphone order for the selected employee. After submitting, the order will be displayed in the grid below.";
                tb_carrierDisplay.Text = empName;

                BindGrid();

            }

            hideLabel();
            

        }
        private void BindGrid()
        {         
            GetRecords();
        }
        void GetRecords()
        {
            string empId = Session["selectedEmpId"].ToString();

            string connString = ConfigurationManager.ConnectionStrings["SQLDB_HDHRP"].ConnectionString;

            DataTable dt = new DataTable();

            try
            {
                using (SqlConnection conn = new SqlConnection(connString))
                {
                    string sql = @" SELECT      FORMAT(order_date, 'yyyy-MM-dd')            AS OrderDate
                                                , phone_number                              AS Phone
                                                , tier                                      AS Tier
                                                , ordered_item                              AS Item
                                                , CASE
                                                    WHEN rogers_account_created = 1 
                                                    THEN 'Yes'
                                                    ELSE 'No'
                                                  END                                       AS Rogers
                                                , CASE
                                                    WHEN board_contribution_paid = 1 
                                                    THEN 'Yes'
                                                    ELSE 'No'
                                                  END                                       AS BoardPaid
                                                , FORMAT(next_eligible_date, 'yyyy-MM-dd')  AS EligibleDate
                                                , ticket_number                             AS Ticket
                                                , location_school                           AS Loc
                                                , carrier_display_name                      AS Carrier
                                                , notes                                     AS Notes
                                                , Id
                                    FROM        [hd_empinquiry_smartphone_latest]
                                    WHERE       employee_id = @EmployeeID 
                                    AND         deleted_by = ''
                                    ORDER BY    Id DESC";

                    using (SqlCommand cmd = new SqlCommand(sql, conn))
                    {
                        cmd.Parameters.AddWithValue("@EmployeeID", empId);

                        using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                        {
                            da.Fill(dt);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                Loggers.Log("Error occurred  " + Session["username"] + " . Error: " + ex.Message);
                Loggers.Log("Stack Trace: " + ex.StackTrace);
                Loggers.Log("Inner Exception: " + (ex.InnerException != null ? ex.InnerException.Message : "N/A"));
                Loggers.Log("Source: " + ex.Source);
                ClientScript.RegisterStartupScript(this.GetType(), "alert", "alert('An error occurred while loading parameters. Please try again later.');", true);
            }

            smartphoneOrdersGrid.DataSource = dt;
            smartphoneOrdersGrid.DataBind();
            

            //if (dt.Rows.Count == 0)
            //{
            //    lbllist.Text = "No data to display in the grid.";
            //}
            //else
            //{
            //    lbllist.Text = "Please find the smartphone orders displayed in the grid for the selected employee.";
            //}
        }

        public DateTime? selectedOrderDate { get; set; }
        public string phoneNumber { get; set; }
        public string selectedTier { get; set; }
        public string selectedItem { get; set; }
        public string isRogersYesSelected { get; set; }
        public string isBoardYesSelected { get; set; }
        public DateTime? selectedEligibleDateTime { get; set; }
        public string notes { get; set; }

        public string ticketNumber { get; set; }
        public string locationSchool { get; set; }
        public string carrierDisplay { get; set; }


        protected void btnAdd_Click(object sender, EventArgs e)
        {
            // Logic to add a new order
            // You can collect data from input fields and insert it into your database
            // After adding, re-bind the grid to show the new data

            //MessageBox.Show("update : " + Session["update"]);

            bool savednewrecord = false;

            if (DateTime.TryParse(tb_orderDate.Text, out DateTime parsedDate))
            {
                selectedOrderDate = parsedDate;
            }

            phoneNumber = !string.IsNullOrEmpty(tb_phoneNumber.Text) ? new string(tb_phoneNumber.Text.Where(char.IsDigit).ToArray()) : string.Empty;

            selectedTier = ddl_tier.SelectedValue;

            selectedItem = ddl_orderedItem.SelectedValue;

            isRogersYesSelected = rbl_RogersYesNo.SelectedIndex != -1 ? rbl_RogersYesNo.SelectedValue : string.Empty;

            isBoardYesSelected = rbl_BoardYesNo.SelectedIndex != -1 ? rbl_BoardYesNo.SelectedValue : string.Empty;

            if (DateTime.TryParse(tb_eligibleDate.Text, out DateTime parsedDate2))
            {
                selectedEligibleDateTime = parsedDate2;
            }

            ticketNumber = !string.IsNullOrEmpty(tb_ticketNumber.Text) ? tb_ticketNumber.Text : string.Empty;
            locationSchool = !string.IsNullOrEmpty(tb_locationSchool.Text) ? tb_locationSchool.Text : string.Empty;
            carrierDisplay = !string.IsNullOrEmpty(tb_carrierDisplay.Text) ? tb_carrierDisplay.Text : string.Empty;
            notes = !string.IsNullOrEmpty(tb_notes.Text) ? tb_notes.Text : string.Empty;
         
            bool update = Convert.ToBoolean(Session["update"]);

            // logic to save the collected data to the database
            if (update)
            {
                updateRecords();
                lblsubmit.Text = "Smartphone order modified successfully!";
                lblsubmit.Style["display"] = "block"; // Ensure it is visible if previously hidden  
            }
            else
            {
                savednewrecord = SaveRecords();
                if (savednewrecord)
                {
                    lblsubmit.Text = "Smartphone order added successfully!";
                    lblsubmit.Style["display"] = "block"; // Ensure it is visible if previously hidden
                }
            }
            // Register the JavaScript function to run after the page loads
            ClientScript.RegisterStartupScript(this.GetType(), "HideLabelScript", "hideLabel();", true);

            BindGrid();
            
            if (!update && savednewrecord)
            {
                int index = 0;
                smartphoneOrdersGrid.SelectedIndex = index;
                smartphoneOrdersGrid.SelectedRowStyle.BackColor = ColorTranslator.FromHtml("#d4edda");
                smartphoneOrdersGrid.SelectedRowStyle.Font.Bold = true;
            }

            ClearFormControls();

        }
        void updateRecords()
        {
            try
            {
                string sql = @"
                                UPDATE  hd_empinquiry_smartphone_latest
                                SET     order_date = @OrderDate
                                        , phone_number = @PhoneNumber
                                        , tier = @Tier
                                        , ordered_item = @OrderedItem
                                        , rogers_account_created = @RogersAccountCreated
                                        , board_contribution_paid = @BoardContributionPaid
                                        , next_eligible_date = @NextEligibleDate
                                        , ticket_number = @ticketNumber
                                        , location_school = @location
                                        , carrier_display_name = @carrier
                                        , modified_by = @modifiedby
                                        , modified_date = getdate()
                                        , notes = @Notes
                                WHERE   Id = @Id";

                using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["SQLDB_HDHRP"].ConnectionString))
                {
                    using (SqlCommand cmd = new SqlCommand(sql, con))
                    {
                       
                        cmd.Parameters.AddWithValue("@OrderDate", selectedOrderDate);
                        cmd.Parameters.AddWithValue("@PhoneNumber", phoneNumber);
                        cmd.Parameters.AddWithValue("@Tier", selectedTier);
                        cmd.Parameters.AddWithValue("@OrderedItem", selectedItem);
                        cmd.Parameters.AddWithValue("@RogersAccountCreated", isRogersYesSelected);
                        cmd.Parameters.AddWithValue("@BoardContributionPaid", isBoardYesSelected);
                        cmd.Parameters.AddWithValue("@NextEligibleDate", selectedEligibleDateTime);
                        cmd.Parameters.AddWithValue("@ticketNumber", ticketNumber);
                        cmd.Parameters.AddWithValue("@location", locationSchool);
                        cmd.Parameters.AddWithValue("@carrier", carrierDisplay);
                        cmd.Parameters.AddWithValue("@modifiedby", Session["username"].ToString());
                        cmd.Parameters.AddWithValue("@Notes", notes);
                        cmd.Parameters.AddWithValue("@Id", hfId.Value);

                        con.Open();
                        cmd.ExecuteNonQuery();
                        con.Close();


                    }
                }
            }
            catch (Exception e) 
            {
                Loggers.Log("Error occurred  " + Session["username"] + " . Error: " + e.Message);
                Loggers.Log("Stack Trace: " + e.StackTrace);
                Loggers.Log("Inner Exception: " + (e.InnerException != null ? e.InnerException.Message : "N/A"));
                Loggers.Log("Source: " + e.Source);
                ClientScript.RegisterStartupScript(this.GetType(), "alert", "alert('An error occurred while loading parameters. Please try again later.');", true);
            }
        }

        bool SaveRecords()
        {
            try
            {
               
                string sql = @"INSERT INTO [hd_empinquiry_smartphone_latest]
                (
                    employee_id
                    , employee_name
                    , job_description
                    , order_date
                    , phone_number
                    , tier
                    , ordered_item
                    , rogers_account_created
                    , board_contribution_paid
                    , next_eligible_date
                    , ticket_number
                    , location_school
                    , carrier_display_name
                    , notes
                    , created_by
                    , created_date
                    , modified_by
                    , modified_date
                    , deleted_by
                    , deleted_date
                )
                VALUES
                (
                    @EmployeeID,
                    @EmployeeName,
                    @JobDescription,
                    @OrderDate,
                    @PhoneNumber,
                    @Tier,
                    @OrderedItem,
                    @RogersAccountCreated,
                    @BoardContributionPaid,
                    @NextEligibleDate,
                    @TicketNumber,
                    @LocationSchool,
                    @CarrierDisplayName,
                    @Notes,
                    @CreatedBy,
                    SYSDATETIME(),
                    '',
                    '',
                    '',
                    ''

                )";
                using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["SQLDB_HDHRP"].ConnectionString))
                {
                    using (SqlCommand cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@EmployeeID", Session["selectedEmpId"].ToString());
                        cmd.Parameters.AddWithValue("@EmployeeName", $"{Session["selectedSurname"]}, {Session["selectedFirstname"]}");
                        cmd.Parameters.AddWithValue("@JobDescription", Session["selectedEmpJob"].ToString());
                        cmd.Parameters.AddWithValue("@OrderDate", selectedOrderDate);
                        cmd.Parameters.AddWithValue("@PhoneNumber", phoneNumber);
                        cmd.Parameters.AddWithValue("@Tier", selectedTier);
                        cmd.Parameters.AddWithValue("@OrderedItem", selectedItem);
                        cmd.Parameters.AddWithValue("@RogersAccountCreated", isRogersYesSelected);
                        cmd.Parameters.AddWithValue("@BoardContributionPaid", isBoardYesSelected);
                        cmd.Parameters.AddWithValue("@NextEligibleDate", selectedEligibleDateTime);
                        cmd.Parameters.AddWithValue("@TicketNumber", ticketNumber);
                        cmd.Parameters.AddWithValue("@LocationSchool", locationSchool);
                        cmd.Parameters.AddWithValue("@CarrierDisplayName", carrierDisplay);
                        cmd.Parameters.AddWithValue("@Notes", notes);
                        cmd.Parameters.AddWithValue("@CreatedBy", Session["username"].ToString());

                        con.Open();
                        cmd.ExecuteNonQuery();
                        con.Close();
                    }
                }
            }
            
            catch (Exception ex)
            {
                lblsubmit.Text = "Order Date is missing !";
                lblsubmit.Style["display"] = "block"; // Ensure it is visible if previously hidden
                tb_orderDate.Focus();
                return false;
            }
            return true;

        }
        void hideLabel()
        {
            lblsubmit.Text = "";
            lblsubmit.Style["display"] = "none"; // hide

        }

        protected void ddl_tier_SelectedIndexChanged(object sender, EventArgs e)
        {
            hideLabel();
        }

        protected void ddl_orderedItem_SelectedIndexChanged(object sender, EventArgs e)
        {
            hideLabel();
        }
        private void ClearFormControls()
        {
            tb_orderDate.Text = string.Empty;
            tb_phoneNumber.Text = string.Empty;
            tb_eligibleDate.Text = string.Empty;
            tb_notes.Text = string.Empty;
            tb_ticketNumber.Text = string.Empty;
            tb_locationSchool.Text = string.Empty;
            tb_carrierDisplay.Text = $"{Session["selectedFirstname"]} {Session["selectedSurname"]}"; 

            ddl_tier.SelectedIndex = 0;
            ddl_orderedItem.SelectedIndex = 0;

            rbl_RogersYesNo.SelectedIndex = 0;
            rbl_BoardYesNo.SelectedIndex = 0;

            Session["update"] = false;
            btn_Add.Text = "Add Smartphone Order";
            btn_Add.CssClass = "btn btn-success mb-3";
            hfId.Value = "";

            //div_smartPhoneOrderform.Attributes["class"] = "announcement";
            //lblFormTitle.Text = "Please Submit New Smartphone Order";

        }

        protected void btnEdit_Click(object sender, EventArgs e)
        {
            LinkButton btn = (LinkButton)sender;

            int rowIndex = Convert.ToInt32(btn.CommandArgument);
            smartphoneOrdersGrid.SelectedIndex = rowIndex;
            smartphoneOrdersGrid.SelectedRowStyle.BackColor = ColorTranslator.FromHtml("#FFF3CD");
            smartphoneOrdersGrid.SelectedRowStyle.Font.Bold = true;

            //div_smartPhoneOrderform.Attributes["class"] = "announcement-modify";
            //lblFormTitle.Text = "Please Modify Smartphone Order";

            try
            {


                int id = Convert.ToInt32(
                    smartphoneOrdersGrid.DataKeys[rowIndex].Value);

                // Use this id to retrieve the row from the database
                string sql = @" SELECT *
                                FROM hd_empinquiry_smartphone_latest
                                WHERE Id = @Id";
                using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["SQLDB_HDHRP"].ConnectionString))
                {
                    con.Open();
                    using (SqlCommand cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@Id", id);
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.HasRows)
                            {
                                while (reader.Read())
                                {
                                    tb_orderDate.Text =
                                        Convert.ToDateTime(reader["order_date"]).ToString("yyyy-MM-dd");
                                    tb_phoneNumber.Text = reader["phone_number"].ToString();
                                    ddl_tier.SelectedValue = reader["tier"].ToString();
                                    ddl_orderedItem.SelectedValue = reader["ordered_item"].ToString();
                                    rbl_RogersYesNo.SelectedValue =
                                        reader["rogers_account_created"].ToString() == "True"? "1":"0";
                                    rbl_BoardYesNo.SelectedValue =
                                        reader["board_contribution_paid"].ToString() == "True"? "1":"0";
                                    tb_eligibleDate.Text =
                                        Convert.ToDateTime(reader["next_eligible_date"])
                                        .ToString("yyyy-MM-dd");
                                    tb_ticketNumber.Text = reader["ticket_number"].ToString();
                                    tb_locationSchool.Text = reader["location_school"].ToString();
                                    tb_carrierDisplay.Text = reader["carrier_display_name"].ToString();
                                    tb_notes.Text = reader["notes"].ToString();
                                }
                            }
                        }
                    }
                }
                hfId.Value = id.ToString();
                Session["update"] = true;
                btn_Add.Text = "Modify Smartphone Order";
                btn_Add.CssClass = "btn btn-warning";
                hideLabel();


            }
            catch (Exception ex)
            {
                Loggers.Log("Error occurred  " + Session["username"] + " . Error: " + ex.Message);
                Loggers.Log("Stack Trace: " + ex.StackTrace);
                Loggers.Log("Inner Exception: " + (ex.InnerException != null ? ex.InnerException.Message : "N/A"));
                Loggers.Log("Source: " + ex.Source);
                ClientScript.RegisterStartupScript(this.GetType(), "alert", "alert('An error occurred while loading parameters. Please try again later.');", true);
            }

        }

        protected void btnDelete_Click(object sender, EventArgs e) // Soft Delete
        {
            LinkButton btn = (LinkButton)sender;
            int rowIndex = Convert.ToInt32(btn.CommandArgument);

            try
            {
                int id = Convert.ToInt32(
                    smartphoneOrdersGrid.DataKeys[rowIndex].Value);

                string sql = @" UPDATE  hd_empinquiry_smartphone_latest 
                                SET     deleted_by = @deletedby
                                        , deleted_date = getdate()
                                WHERE   Id = @Id";
                using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["SQLDB_HDHRP"].ConnectionString))
                {
                    using (SqlCommand cmd = new SqlCommand(sql, con))
                    {
                        cmd.Parameters.AddWithValue("@deletedby", Session["username"].ToString());
                        cmd.Parameters.AddWithValue("@Id", id);
                        con.Open();
                        cmd.ExecuteNonQuery();
                        con.Close();
                    }
                }
                BindGrid();
                hideLabel();
                
            }
            catch (Exception ex) 
            {
                Loggers.Log("Error occurred  " + Session["username"] + " . Error: " + ex.Message);
                Loggers.Log("Stack Trace: " + ex.StackTrace);
                Loggers.Log("Inner Exception: " + (ex.InnerException != null ? ex.InnerException.Message : "N/A"));
                Loggers.Log("Source: " + ex.Source);
                ClientScript.RegisterStartupScript(this.GetType(), "alert", "alert('An error occurred while loading parameters. Please try again later.');", true);
            }
        }

        protected void btn_Clear_Click(object sender, EventArgs e)
        {
            ClearFormControls();
            hideLabel();
        }

        protected void linkBtn_Click(object sender, EventArgs e)
        {
            panelsmart.Visible = !panelsmart.Visible;
            hideLabel();
        }
    }
}