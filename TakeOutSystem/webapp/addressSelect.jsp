<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="com.takeout.dao.AddressDao, com.takeout.entity.Address, java.util.List" %>
<%
    HttpSession sess = request.getSession();
    com.takeout.entity.User u = (com.takeout.entity.User) sess.getAttribute("user");
    List<Address> addrList = null;
    if (u != null) {
        AddressDao dao = new AddressDao();
        addrList = dao.findByUserId(u.getId());
    }
    request.setAttribute("addrList", addrList);
%>
<select name="addressId" class="form-select" required>
    <option value="">请选择收货地址</option>
    <c:forEach items="${addrList}" var="addr">
        <option value="${addr.id}" ${addr.isDefault == 1 ? 'selected' : ''}>${addr.contactName} - ${addr.contactPhone} - ${addr.detail}</option>
    </c:forEach>
</select>
<p class="mt-2"><a href="address?action=list" target="_blank">管理收货地址</a></p>
