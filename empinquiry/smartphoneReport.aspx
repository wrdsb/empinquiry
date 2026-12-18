<%@ Page Title="" Language="C#" MasterPageFile="~/Main.Master" AutoEventWireup="true" CodeBehind="smartphoneReport.aspx.cs" Inherits="empinquiry.smartphoneReport" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="https://code.jquery.com/ui/1.13.1/themes/base/jquery-ui.css" />
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://code.jquery.com/ui/1.13.1/jquery-ui.js"></script>
    <script>
        function setToDate() {

            var fromDate = document.getElementById('<%= tb_fromDate.ClientID %>').value;

            if (fromDate) {

                var dt = new Date(fromDate);

                dt.setMonth(dt.getMonth() + 3);

                var yyyy = dt.getFullYear();
                var mm = String(dt.getMonth() + 1).padStart(2, '0');
                var dd = String(dt.getDate()).padStart(2, '0');

                document.getElementById('<%= tb_toDate.ClientID %>').value =
                    yyyy + '-' + mm + '-' + dd;
            }
        }


        $(document).on("input", "#tb_phoneNumber", function () {
            //console.log("Input detected: " + this.value); // Check F12 console
            this.value = this.value.replace(/[^0-9\s\-()+]/g, '');
        });

    </script>
    <style>
        .compact-grid th,
        .compact-grid td {
            font-size: 12.5px; /* Adjust to 11px or 12.5px as needed */
            padding: 6px 8px; /* Optional: slightly tighter cell padding to match smaller text */
            vertical-align: middle;
        }

        /* Keep the muted Added/Modified text slightly smaller than the main row text */
        .compact-grid .small {
            font-size: 11.5px;
        }
    </style>

</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <div class="container">
        <div class="row">
            <div class="col-md-12">
                <asp:Panel ID="pnlDateRange" runat="server" GroupingText="Filter By Date Range">
                    <!-- Place your web controls inside here -->
                    <asp:Table runat="server" CssClass="compact-grid">
                        <asp:TableRow>
                            <asp:TableCell>
                                <asp:Label runat="server">Date Type</asp:Label>
                                <asp:DropDownList ID="ddl_DateType" Width="200px" runat="server" CssClass="form-control">
                                    <asp:ListItem Text="Order/Assignment Date" Value="ORDER_DATE"></asp:ListItem>
                                    <asp:ListItem Text="Eligibility Date" Value="ELIGIBLE_DATE"></asp:ListItem>
                                </asp:DropDownList>
                            </asp:TableCell>
                            <asp:TableCell>
                                <asp:Label runat="server">From Date</asp:Label>
                                <asp:TextBox ID="tb_fromDate" Width="150px" runat="server" CssClass="form-control" TextMode="Date" onchange="setToDate();"></asp:TextBox>
                            </asp:TableCell>
                            <asp:TableCell>
                                <asp:Label runat="server">To Date</asp:Label>
                                <asp:TextBox ID="tb_toDate" Width="150px" runat="server" CssClass="form-control" TextMode="Date"></asp:TextBox>
                            </asp:TableCell>
                        </asp:TableRow>
                    </asp:Table>
                </asp:Panel>

                <asp:Panel ID="panelsmart" runat="server" GroupingText="Other Filters" DefaultButton="btn_View">
                    <asp:Table runat="server" CssClass="compact-grid">
                        <asp:TableRow>
                            <asp:TableCell>
                                Phone Number                      
                                <asp:TextBox ID="tb_phoneNumber" runat="server" Width="150px" CssClass="form-control" ClientIDMode="Static"></asp:TextBox>
                            </asp:TableCell>
                            <asp:TableCell>
                                Tier
                                <asp:DropDownList ID="ddl_tier" runat="server" AutoPostBack="true" Width="150px" CssClass="form-control" OnSelectedIndexChanged="ddl_tier_SelectedIndexChanged">
                                    <asp:ListItem Text="" Value="" Selected="true"></asp:ListItem>
                                    <asp:ListItem Text="Tier1" Value="Tier1" />
                                    <asp:ListItem Text="Tier2" Value="Tier2" />
                                    <asp:ListItem Text="Tier3" Value="Tier3" />
                                    <asp:ListItem Text="Tier4" Value="Tier4" />
                                </asp:DropDownList>
                            </asp:TableCell>
                            <asp:TableCell>
                                Item
                                 <asp:DropDownList ID="ddl_orderedItem" runat="server" AutoPostBack="true" Width="150px" CssClass="form-control" OnSelectedIndexChanged="ddl_orderedItem_SelectedIndexChanged">
                                     <asp:ListItem Text="" Value="" Selected="true"></asp:ListItem>
                                     <asp:ListItem Text="SIM" Value="SIM" />
                                     <asp:ListItem Text="Phone" Value="Phone" />
                                     <asp:ListItem Text="Reimbursement" Value="Reimbursement" />
                                 </asp:DropDownList>
                            </asp:TableCell>
                            <asp:TableCell>
                                Rogers Account Created
                                 <asp:DropDownList ID="ddl_RogersYesNo" runat="server" AutoPostBack="true" Width="150px" CssClass="form-control">
                                     <asp:ListItem Text="" Value="" Selected="true"></asp:ListItem>
                                     <asp:ListItem Text="Yes" Value="1"></asp:ListItem>
                                     <asp:ListItem Text="No" Value="0"></asp:ListItem>
                                 </asp:DropDownList>
                            </asp:TableCell>
                            <asp:TableCell>
                                Board Contribution Paid
                                <asp:DropDownList ID="ddl_BoardYesNo" runat="server" AutoPostBack="true" Width="150px" CssClass="form-control">
                                    <asp:ListItem Text="" Value="" Selected="true"></asp:ListItem>
                                    <asp:ListItem Text="Yes" Value="1"></asp:ListItem>
                                    <asp:ListItem Text="No" Value="0"></asp:ListItem>
                                </asp:DropDownList>
                            </asp:TableCell>
                        </asp:TableRow>
                    </asp:Table>
                </asp:Panel>

                <asp:Button ID="btn_Clear" runat="server" CssClass="btn btn-primary" Text="Clear" OnClick="btn_Clear_Click" />
                <asp:Button ID="btn_View" runat="server" CssClass="btn btn-primary" Text="View" OnClick="btnView_Click" />
                <asp:Button ID="btn_GenerateCSV" runat="server" CssClass="btn btn-primary" Text="Generate CSV File" OnClick="btn_GenerateCSV_Click" />





                <!-- For Grid -->
                <asp:GridView ID="smartphoneOrdersGrid" runat="server" DataKeyNames="Id" AutoGenerateColumns="False" CssClass="table-responsive table-bordered compact-grid">
                    <Columns>
                        <asp:BoundField DataField="EmpId" HeaderText="Emp ID" />
                        <asp:BoundField DataField="Name" HeaderText="Name" />
                        <asp:BoundField DataField="Phone" HeaderText="Phone #" />
                        <asp:BoundField DataField="Tier" HeaderText="Tier" />
                        <asp:BoundField DataField="Item" HeaderText="Item" />
                        <asp:BoundField DataField="Rogers" HeaderText="Rogers" />
                        <asp:BoundField DataField="BoardPaid" HeaderText="Board Paid" />
                        <asp:BoundField DataField="Ticket" HeaderText="Ticket #" />
                        <asp:BoundField DataField="Location" HeaderText="Location/School" />
                        <asp:BoundField DataField="Carrier" HeaderText="Carrier Display Name" />
                        <asp:BoundField DataField="OrderDate" HeaderText="Order Date" DataFormatString="{0:MM/dd/yyyy}" >
                            <HeaderStyle Wrap="False" CssClass="col-date-nowrap" />
                            <ItemStyle Wrap="False" CssClass="col-date-nowrap" />
                        </asp:BoundField>
                        <asp:BoundField DataField="EligibleDate" HeaderText="Eligible Date" DataFormatString="{0:MM/dd/yyyy}" >
                            <HeaderStyle Wrap="False" CssClass="col-date-nowrap" />
                            <ItemStyle Wrap="False" CssClass="col-date-nowrap" />
                        </asp:BoundField>
                    </Columns>
                </asp:GridView>

            </div>
        </div>
    </div>
</asp:Content>
