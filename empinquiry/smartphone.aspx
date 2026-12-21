<%@ Page Title="" Language="C#" MasterPageFile="~/Main.Master" AutoEventWireup="true" CodeBehind="smartphone.aspx.cs" Inherits="empinquiry.smartphone" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="https://code.jquery.com/ui/1.13.1/themes/base/jquery-ui.css" />
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://code.jquery.com/ui/1.13.1/jquery-ui.js"></script>
    <script>
        function setEligibleDate() {

            var orderDate = document.getElementById('<%= tb_orderDate.ClientID %>').value;

            if (orderDate) {

                var dt = new Date(orderDate);

                dt.setFullYear(dt.getFullYear() + 3);

                var yyyy = dt.getFullYear();
                var mm = String(dt.getMonth() + 1).padStart(2, '0');
                var dd = String(dt.getDate()).padStart(2, '0');

                document.getElementById('<%= tb_eligibleDate.ClientID %>').value =
                    yyyy + '-' + mm + '-' + dd;
            }
        }


        $(document).on("input", "#tb_phoneNumber", function () {
            //console.log("Input detected: " + this.value); // Check F12 console
            this.value = this.value.replace(/[^0-9\s\-()+]/g, '');
        });



    </script>


    <script type="text/javascript">
        function hideLabel() {
            // Option A: Instant hide after delay
            setTimeout(function () {
                document.getElementById('<%= lblsubmit.ClientID %>').style.display = 'none';
            }, 5000); // 5000 milliseconds = 5 seconds       
        }
    </script>

    <style>
        /* Style the container */
        .custom-radio-list {
            font-family: Arial, sans-serif;
            gap: 20px;
            display: flex;
        }

            /* Align and clean up the label text */
            .custom-radio-list label {
                margin-left: 4px;
                margin-right: 14px;
                margin-bottom: 0; /* Overrides Bootstrap's default bottom margin */
                vertical-align: middle;
                cursor: pointer;
                color: #333;
                line-height: 1;
            }

            /* Align and Style the radio input itself */
            .custom-radio-list input[type="radio"] {
                cursor: pointer;
                transform: scale(1.2); /* Make buttons slightly larger */
                vertical-align: middle;
                margin-top: 0;
            }

            /* Hover effect on the labels */
            .custom-radio-list label:hover {
                color: #007bff;
            }
        /* Existing green style */
        .announcement {
            background-color: #d4edda;
            border: 1px solid #c3e6cb;
            color: #155724;
            padding: 10px;
            border-radius: 4px;
        }

        /* New orange style for modify mode */
        .announcement-modify {
            background-color: #fff3cd;
            border: 1px solid #ffeeba;
            color: #856404;
            padding: 10px;
            border-radius: 4px;
        }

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
                <div style="background-color: aliceblue; border: 1px dotted lightskyblue; color: dimgrey; padding: 10px; border-radius: 4px; font-size: medium">
                    <asp:Label ID="lblSelectedEmployee"
                        runat="server"
                        Font-Bold="true">                       
                    </asp:Label>
                </div>
                <%-- <br />--%>
                <%--<div class="announcement">
                    <asp:Label ID="lblinfo"
                        runat="server"
                        Font-Bold="true">                       
                    </asp:Label>
                </div>--%>
                <fieldset id="fd_smpOrderForm" runat="server">
                    <legend>
                        <asp:LinkButton ID="linkBtn" runat="server" OnClick="linkBtn_Click" Text="Smartphone Order Form" ToolTip="Click here to Minimize or Maximize Form"></asp:LinkButton>
                    </legend>

                    <asp:Panel ID="panelsmart" BorderStyle="None" runat="server" DefaultButton="btn_Add" BorderColor="LightGray" CssClass="card card-body mb-4 bg-light">
                        <%--<div id="div_smartPhoneOrderform" runat="server" class="announcement">
                            <asp:Label ID="lblFormTitle"
                                runat="server"
                                Font-Bold="true"
                                Text="Please Submit New Smartphone Order">                       
                            </asp:Label>
                        </div>--%>

                        <asp:Table runat="server" CssClass="compact-grid ">


                            <asp:TableRow>
                                <asp:TableCell>Order/Assignment Date  </asp:TableCell>
                                <asp:TableCell>
                                    <asp:TextBox ID="tb_orderDate" Width="170px" runat="server" ClientIDMode="Static" CssClass="form-control" onchange="setEligibleDate();"></asp:TextBox>
                                    <!-- JavaScript -->
                                    <script type="text/javascript">
                                        $(function () {
                                            $("#tb_orderDate").datepicker({
                                                dateFormat: "yy-mm-dd" // In jQuery UI, 'yy' stands for a 4-digit year
                                            });
                                        });
                                    </script>
                                </asp:TableCell>
                                <asp:TableCell>Phone Number</asp:TableCell>
                                <asp:TableCell>
                                    <asp:TextBox ID="tb_phoneNumber" runat="server" Width="170px" TextMode="Phone" CssClass="form-control" ClientIDMode="Static"></asp:TextBox>
                                </asp:TableCell>
                                <asp:TableCell>Tier</asp:TableCell>
                                <asp:TableCell>
                                    <asp:DropDownList ID="ddl_tier" runat="server" AutoPostBack="true" Width="170px" CssClass="form-control" OnSelectedIndexChanged="ddl_tier_SelectedIndexChanged">
                                        <asp:ListItem Text="Tier1" Value="Tier1" />
                                        <asp:ListItem Text="Tier2" Value="Tier2" />
                                        <asp:ListItem Text="Tier3" Value="Tier3" />
                                        <asp:ListItem Text="Tier4" Value="Tier4" />
                                    </asp:DropDownList>
                                </asp:TableCell>
                            </asp:TableRow>


                            <asp:TableRow>
                                <asp:TableCell>Item</asp:TableCell>
                                <asp:TableCell>
                                    <asp:DropDownList ID="ddl_orderedItem" runat="server" AutoPostBack="true" Width="170px" CssClass="form-control" OnSelectedIndexChanged="ddl_orderedItem_SelectedIndexChanged">
                                        <asp:ListItem Text="SIM" Value="SIM" />
                                        <asp:ListItem Text="Phone" Value="Phone" />
                                        <asp:ListItem Text="Reimbursement" Value="Reimbursement" />
                                    </asp:DropDownList>
                                </asp:TableCell>
                                <asp:TableCell>Rogers Account Created</asp:TableCell>
                                <asp:TableCell>
                                    <asp:RadioButtonList ID="rbl_RogersYesNo" runat="server" RepeatDirection="Horizontal" RepeatLayout="Flow" CssClass="custom-radio-list">
                                        <asp:ListItem Text="Yes" Value="1" Selected="True"></asp:ListItem>
                                        <asp:ListItem Text="No" Value="0"></asp:ListItem>
                                    </asp:RadioButtonList>
                                </asp:TableCell>
                                <asp:TableCell>Board Contribution Paid</asp:TableCell>
                                <asp:TableCell>
                                    <asp:RadioButtonList ID="rbl_BoardYesNo" runat="server" RepeatDirection="Horizontal" RepeatLayout="Flow" CssClass="custom-radio-list">
                                        <asp:ListItem Text="Yes" Value="1" Selected="True"></asp:ListItem>
                                        <asp:ListItem Text="No" Value="0"></asp:ListItem>
                                    </asp:RadioButtonList>
                                </asp:TableCell>
                            </asp:TableRow>

                            <asp:TableRow>
                                <asp:TableCell>Next Eligible Date</asp:TableCell>
                                <asp:TableCell>
                                    <asp:TextBox ID="tb_eligibleDate" Width="170px" runat="server" ClientIDMode="Static" CssClass="form-control"></asp:TextBox>
                                    <script type="text/javascript">
                                        $(function () {
                                            $("#tb_eligibleDate").datepicker({
                                                dateFormat: "yy-mm-dd" // In jQuery UI, 'yy' stands for a 4-digit year
                                            });
                                        });
                                    </script>
                                </asp:TableCell>
                                <asp:TableCell>Ticket #</asp:TableCell>
                                <asp:TableCell>
                                    <asp:TextBox ID="tb_ticketNumber" Width="170px" runat="server" ClientIDMode="Static" CssClass="form-control"></asp:TextBox>
                                    <%--<asp:HyperLink
                                        ID="lnkGoogleFolder"
                                        runat="server"
                                        Text="Open Google Folder"
                                        Target="_blank" NavigateUrl="https://drive.google.com/drive/folders/1b0ClP5MY2XEAMFTpOo46LTmtORJ4UXak">
                                    </asp:HyperLink>--%>
                                </asp:TableCell>
                                <asp:TableCell>Location/School  </asp:TableCell>
                                <asp:TableCell>
                                    <asp:TextBox ID="tb_locationSchool" Width="170px" runat="server" ClientIDMode="Static" CssClass="form-control"></asp:TextBox>
                                </asp:TableCell>
                            </asp:TableRow>

                            <asp:TableRow>
                                <asp:TableCell>Carrier Display Name</asp:TableCell>
                                <asp:TableCell>
                                    <asp:TextBox ID="tb_carrierDisplay" runat="server" Width="170px" CssClass="form-control" ClientIDMode="Static"></asp:TextBox>
                                </asp:TableCell>
                                <asp:TableCell>Notes</asp:TableCell>
                                <asp:TableCell ColumnSpan="3">
                                    <asp:TextBox ID="tb_notes" runat="server" CssClass="form-control" TextMode="MultiLine"
                                        MaxLength="400">
                                    </asp:TextBox>
                                </asp:TableCell>
                            </asp:TableRow>


                            <asp:TableRow>
                                <asp:TableCell>
                                    <asp:Button ID="btn_Clear" runat="server" CssClass="btn btn-primary" Text="Clear" OnClick="btn_Clear_Click" />
                                </asp:TableCell>
                                <asp:TableCell>
                                    <asp:Button ID="btn_Add" runat="server" CssClass="btn btn-success mb-3" Text="Add Smartphone Order" OnClick="btnAdd_Click" />
                                </asp:TableCell>
                                <asp:TableCell ColumnSpan="2">
                                    <asp:Label ID="lblsubmit"
                                        runat="server"
                                        Font-Bold="true" ForeColor="CornflowerBlue" Font-Size="Larger">
                                    </asp:Label>
                                </asp:TableCell>
                            </asp:TableRow>

                        </asp:Table>

                    </asp:Panel>
                    <br />
                </fieldset>
                <%-- <div class="announcement">
                    <asp:Label ID="lbllist"
                        runat="server"
                        Font-Bold="true">
                    </asp:Label>
                </div>--%>

                <!-- For Grid -->
                <fieldset id="fd_spDetails" runat="server">
                    <legend>Smartphone Order Details</legend>
                    <asp:GridView ID="smartphoneOrdersGrid" runat="server" DataKeyNames="Id" AutoGenerateColumns="False" CssClass="table-responsive table-bordered compact-grid">
                        <Columns>
                            <asp:BoundField DataField="OrderDate" HeaderText="Order/Assignment Date" DataFormatString="{0:MM/dd/yyyy}" >
                                <HeaderStyle Wrap="False" CssClass="col-date-nowrap" />
                                <ItemStyle Wrap="False" CssClass="col-date-nowrap" />
                            </asp:BoundField>
                            <asp:BoundField DataField="Phone" HeaderText="Phone #" />
                            <asp:BoundField DataField="Tier" HeaderText="Tier" />
                            <asp:BoundField DataField="Item" HeaderText="Item" />
                            <asp:BoundField DataField="Rogers" HeaderText="Rogers" />
                            <asp:BoundField DataField="BoardPaid" HeaderText="Board Paid" />
                            <asp:BoundField DataField="EligibleDate" HeaderText="Eligible Date" DataFormatString="{0:MM/dd/yyyy}" >
                                <HeaderStyle Wrap="False" CssClass="col-date-nowrap" />
                                <ItemStyle Wrap="False" CssClass="col-date-nowrap" />
                            </asp:BoundField>
                            <asp:BoundField DataField="Ticket" HeaderText="Ticket #" />
                            <asp:BoundField DataField="Loc" HeaderText="Location/School" />
                            <asp:BoundField DataField="Carrier" HeaderText="Carrier Display Name" />
                            <asp:BoundField DataField="Notes" HeaderText="Notes" />

                            <asp:TemplateField HeaderText="Actions">
                                <ItemTemplate>
                                    <div style="display: flex; gap: 5px; white-space: nowrap;">
                                        <asp:LinkButton ID="btnEdit"
                                            runat="server"
                                            CommandArgument='<%# Container.DataItemIndex %>'
                                            Text="Modify"
                                            CssClass="btn btn-sm btn-warning"
                                            OnClick="btnEdit_Click" />
                                        <asp:LinkButton ID="btnDelete"
                                            runat="server"
                                            Text="Delete"
                                            CssClass="btn btn-sm btn-danger"
                                            CommandArgument='<%# Container.DataItemIndex %>'
                                            OnClick="btnDelete_Click"
                                            OnClientClick="return confirm('Are you sure to delete the smartphone order?');" />
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                    <asp:HiddenField ID="hfId" runat="server" />
                    <br />
                </fieldset>
            </div>
        </div>
    </div>
</asp:Content>
