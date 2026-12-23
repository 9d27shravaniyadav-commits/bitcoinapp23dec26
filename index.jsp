
<%@ page import="java.net.*" %>
<%@ page import="java.net.http.*" %>
<%@ page import="org.json.*" %>
<%@ page import="java.time.Duration" %>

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

					if(coins <= 0)
					{
						out.println("Enter a valid number of coins");
					}
					else
					{
						String apiUrl = "https://api.coingecko.com/api/v3/simple/price?ids=bitcoin&vs_currencies=" + currency;

						HttpClient client = HttpClient.newBuilder()
							.connectTimeout(Duration.ofSeconds(15))
							.build();

						HttpRequest req = HttpRequest.newBuilder()
							.uri(URI.create(apiUrl))
							.timeout(Duration.ofSeconds(20))
							.header("Accept", "application/json")
							.header("User-Agent", "BitcoinApp/1.0")
							.GET()
							.build();

						HttpResponse<String> res = client.send(
							req,
							HttpResponse.BodyHandlers.ofString()
						);

						int status = res.statusCode();
						String jsonData = res.body();

						if(status == 200)
						{
							JSONObject jo = new JSONObject(jsonData);

							if(jo.has("bitcoin") && jo.get("bitcoin") instanceof JSONObject)
							{
								JSONObject bitcoin = jo.getJSONObject("bitcoin");

								if(bitcoin.has(currency))
								{
									double RATE = bitcoin.getDouble(currency);

									double famt = coins * RATE;

									String msg = coins + " Bitcoin = "
										+ String.format("%.2f", famt)
										+ " " + currency.toUpperCase();

									out.println(msg);
								}
								else
								{
									out.println("Currency rate not found");
								}
							}
							else
							{
								out.println("Bitcoin data not found in API response");
							}
						}
						else
						{
							out.println("API Error: HTTP " + status);
							out.println("<br/>Please try again later.");
						}
					}
				}
				catch(NumberFormatException e)
				{
					out.println("Coins should be in numbers only");
				}
				catch(Exception e)
				{
					out.println("Issue: " + e.getMessage());
				}
			}
		%>
	</body>
</html>
