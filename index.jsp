<%@ page import="java.net.*" %>
<%@ page import="java.net.http.*" %>
<%@ page import="org.json.*" %>

<html>
	<head>
		<title>Bitcoin App</title>
		<style>
			*{
				font-size:40px;
				text-align:center;
			}
			body{
				background-color:linen;
			}
		</style>
	</head>
	<body>
		<h1>Bitcoin App</h1>
		<form method="POST">
			<input type="number"
				step="any"
				name="coins"
				placeholder="Enter number of coins"
				required
			/>
			<br/><br/>

			<input type="radio"
				name="currency"
				value="inr"
				checked
			/> INR

			<input type="radio"
				name="currency"
				value="usd"
			/> USD

			<br/><br/>

			<input type="submit"
				value="Find"
				name="btn"
			/>
		</form>
		<%
			if(request.getParameter("btn") != null)
			{
				try
				{
					double coins = Double.parseDouble(request.getParameter("coins"));
					String currency = request.getParameter("currency");

					String apiUrl = "https://api.coingecko.com/api/v3/simple/price?ids=bitcoin&vs_currencies=" + currency;

					HttpClient client = HttpClient.newHttpClient();
					HttpRequest req = HttpRequest.newBuilder()
								.uri(URI.create(apiUrl))
								.GET()
								.build();

					HttpResponse<String> res = client.send(req, HttpResponse.BodyHandlers.ofString());

					String jsonData = res.body();

					JSONObject jo = new JSONObject(jsonData);
					JSONObject bitcoin = jo.getJSONObject("bitcoin");
					double RATE = bitcoin.getDouble(currency);

					double famt = coins * RATE;

					String msg = coins + " Bitcoin = " + String.format("%.2f", famt) + " " + currency.toUpperCase();

					out.println(msg);
				}
				catch(NumberFormatException e)
				{
					out.println("coins shud be in numbers only");
				}
				catch(Exception e)
				{
					out.println("issue " + e);
				}
			}
		%>
	</body>
</html>